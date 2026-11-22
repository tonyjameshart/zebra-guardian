#!/usr/bin/env python3
"""
greptile_review.py - Greptile-style, gate-enforcing code review for this repo.

The change is reviewed WITH its call sites (the Greptile step): the script
takes the git diff, greps the repo for usages of every changed top-level
symbol, and sends diff + caller context + this repo's AGENTS.md hard rules
to the local model (Ollama, qwen3-coder:30b) under the strict rubric below.

Usage:
    python tool/greptile_review.py              Uncommitted changes vs HEAD
    python tool/greptile_review.py HEAD~1       Committed range HEAD~1..HEAD
    python tool/greptile_review.py HEAD~3..HEAD Explicit range

Exit codes:
    0  score >= GATE (default 9.5) - the change passes the quality gate
    1  score <  GATE - fix the listed issues and re-run
    2  tooling error (git failure, Ollama unreachable, unparsable reply)

Environment overrides:
    GREPTILE_MODEL      default qwen3-coder:30b
    GREPTILE_OLLAMA_URL default http://localhost:11434
    GREPTILE_GATE       default 9.5
    GREPTILE_TIMEOUT    default 900 (seconds; local 30b reviews are slow)

Stdlib only. No ripgrep needed - caller context comes from `git grep`.
"""

import json
import os
import re
import subprocess
import sys
import urllib.error
import urllib.request

# =====================================================================
#  CONFIG
# =====================================================================
MODEL = os.environ.get("GREPTILE_MODEL", "qwen3-coder:30b")
OLLAMA_URL = os.environ.get("GREPTILE_OLLAMA_URL", "http://localhost:11434")
GATE = float(os.environ.get("GREPTILE_GATE", "9.5"))
TIMEOUT = int(os.environ.get("GREPTILE_TIMEOUT", "900"))

MAX_SYMBOLS = 12          # changed top-level symbols to trace callers for
MAX_HITS_PER_SYMBOL = 5   # call-site lines kept per symbol
MAX_PER_FILE_CHARS = 6000  # diff cap per file
MAX_DIFF_CHARS = 26000    # total diff cap sent to the model
MAX_CONTEXT_CHARS = 12000  # total caller-context cap
MAX_BRIEF_CHARS = 6000    # AGENTS.md hard-rules digest cap

# =====================================================================
#  REVIEW RUBRIC - Tony, tune the standards here. This text is sent to
#  the model verbatim as the scoring law. The GATE above is the pass
#  mark; the script exits nonzero below it. Do not lower either to make
#  a failing change pass - fix the change instead.
# =====================================================================
RUBRIC = """You are a strict senior code reviewer performing a Greptile-style review of a Flutter/Dart change. The change is shown WITH the call sites of the symbols it touches: judge the change together with its callers, not in isolation. Most real defects live at those seams.

Score the change 0-10 (one decimal) across these dimensions:
1. CORRECTNESS & SAFETY - logic errors, broken or subtly changed behavior at call sites, unsafe assumptions, null/state hazards. The PROJECT RULES DIGEST in the request lists this repo's hard rules (for Zebra Guardian: an LLM may only narrate/draft/search and must never decide, soften, or override a verdict; missing ingredient data means Caution, never Safe; SQLCipher storage stays fail-closed; health data stays local, identifiers from imported documents are discarded, never stored). ANY violation of a stated hard rule caps the score at 6.
2. HYGIENE - analyzer-level problems, dead code, print() calls in lib/ (forbidden), undisposed controllers/subscriptions/timers.
3. TESTS - new or changed behavior with no test coverage caps the score at 8.
4. RESOURCE DISCIPLINE - be demanding: work inside build(), rebuilding a whole screen for a leaf change, eager building of unbounded collections, unbatched database writes, unindexed queries on hot paths, unbounded image decoding, polling/timers without justification, new dependencies with no stated cost. This app's budget is a real phone: CPU, memory, battery, APK size.
5. UX - core flow blocked on network or model work, the screen's primary action pushed below the fold, frame-budget (16 ms) hazards, layouts that break at 200% text scaling, touch targets under 48dp.

Scoring law: a real defect means the score cannot exceed 9. 9.5 or above means "ship it, only nits remain". 10 is flawless. Do not inflate: an average competent change with one genuine problem is a 7-8, not a 9.5.

Respond with JSON ONLY, no prose, in exactly this shape:
{"score": <number>, "summary": "<one sentence>", "issues": [{"severity": "critical|major|minor", "file": "<path>", "line": <integer or null>, "message": "<the concrete problem and the fix>"}]}
If there are no issues, return an empty issues list. Every issue must name the file (and line when known) and say what to change."""

# =====================================================================
#  GIT HELPERS
# =====================================================================


def run(cmd, cwd):
    proc = subprocess.run(
        cmd, cwd=cwd, capture_output=True, text=True,
        encoding="utf-8", errors="replace",
    )
    return proc.returncode, proc.stdout, proc.stderr


def repo_root():
    rc, out, err = run(["git", "rev-parse", "--show-toplevel"], os.getcwd())
    if rc != 0:
        print(f"error: not inside a git repository ({err.strip()})", file=sys.stderr)
        sys.exit(2)
    return out.strip()


def diff_spec(ref):
    """Return the git-diff argument list for the requested review range."""
    if not ref:
        return ["diff", "--no-color", "HEAD", "--", ".", ":!*.lock"]
    if ".." in ref:
        return ["diff", "--no-color", ref, "--", ".", ":!*.lock"]
    return ["diff", "--no-color", f"{ref}..HEAD", "--", ".", ":!*.lock"]


def get_diff(repo, ref):
    spec = diff_spec(ref)
    rc, diff, err = run(["git"] + spec, repo)
    if rc != 0:
        print(f"error: git diff failed ({err.strip()})", file=sys.stderr)
        sys.exit(2)
    name_spec = spec[:]
    name_spec.insert(2, "--name-only")
    rc, names, _ = run(["git"] + name_spec, repo)
    files = [ln for ln in names.splitlines() if ln.strip()]
    return diff, files


def cap_diff(diff):
    """Cap the diff per file, then overall, marking any truncation."""
    chunks = re.split(r"(?m)^(diff --git )", diff)
    # re.split with a capture group yields [pre, sep, body, sep, body, ...]
    pieces = []
    if chunks and chunks[0]:
        pieces.append(chunks[0])
    it = iter(chunks[1:])
    for sep, body in zip(it, it):
        piece = sep + body
        if len(piece) > MAX_PER_FILE_CHARS:
            piece = piece[:MAX_PER_FILE_CHARS] + "\n... [this file's diff truncated]\n"
        pieces.append(piece)
    text = "".join(pieces) if pieces else diff
    if len(text) > MAX_DIFF_CHARS:
        text = text[:MAX_DIFF_CHARS] + "\n... [diff truncated for review size]\n"
    return text


# =====================================================================
#  CALLER CONTEXT (the Greptile step)
# =====================================================================

_DECL = re.compile(
    r"^\+\s*(?:abstract\s+|final\s+|sealed\s+|base\s+|interface\s+)*"
    r"(?:class|enum|mixin|extension|typedef)\s+([A-Za-z_]\w*)"
)
_FUNC = re.compile(
    r"^\+\s*(?:[A-Za-z_][\w<>?,.\[\]]*\s+)*([A-Za-z_]\w*)\s*\([^;{]*\)\s*"
    r"(?:async\s*\*?|sync\s*\*)?\s*\{?\s*$"
)
_KEYWORDS = {
    "if", "for", "while", "switch", "catch", "return", "await", "yield",
    "assert", "print", "super", "this", "new", "const", "var", "final",
    "void", "get", "set", "operator", "override", "main",
}


def changed_symbols(diff):
    symbols = []
    for line in diff.splitlines():
        if not line.startswith("+") or line.startswith("+++"):
            continue
        m = _DECL.match(line) or _FUNC.match(line)
        if m:
            name = m.group(1)
            if name not in _KEYWORDS and name not in symbols:
                symbols.append(name)
        if len(symbols) >= MAX_SYMBOLS:
            break
    return symbols


def caller_context(repo, symbols):
    blocks = []
    total = 0
    for sym in symbols:
        rc, out, _ = run(
            ["git", "grep", "-n", "-w", sym, "--", "*.dart"], repo
        )
        if rc != 0 or not out.strip():
            continue
        hits = [ln for ln in out.splitlines() if ln.strip()]
        block = [f"### {sym} ({len(hits)} usage lines, first {MAX_HITS_PER_SYMBOL} shown)"]
        for ln in hits[:MAX_HITS_PER_SYMBOL]:
            block.append("  " + (ln[:200]))
        text = "\n".join(block)
        if total + len(text) > MAX_CONTEXT_CHARS:
            blocks.append("... [caller context truncated]")
            break
        blocks.append(text)
        total += len(text)
    return "\n".join(blocks)


# =====================================================================
#  PROJECT RULES DIGEST (AGENTS.md hard rules, when the repo has them)
# =====================================================================


def brief_digest(repo):
    path = os.path.join(repo, "AGENTS.md")
    if not os.path.isfile(path):
        return ""
    try:
        with open(path, encoding="utf-8", errors="replace") as fh:
            text = fh.read()
    except OSError:
        return ""
    start = text.find("## 2.")
    end = text.find("\n## 3.", start) if start >= 0 else -1
    digest = text[start:end] if (start >= 0 and end > start) else text
    return digest[:MAX_BRIEF_CHARS]


# =====================================================================
#  MODEL CALL
# =====================================================================


def ask_model(diff_text, files, context, digest):
    user = (
        "PROJECT RULES DIGEST (violations are safety defects):\n"
        + (digest if digest else "(no AGENTS.md in this repo)")
        + "\n\nCHANGED FILES:\n"
        + ("\n".join(files) if files else "(none)")
        + "\n\nDIFF:\n"
        + diff_text
        + "\n\nCALL-SITE CONTEXT (usages of the changed symbols elsewhere "
          "in the repo - review the change WITH its callers):\n"
        + (context if context else "(no usages found)")
        + "\n\nRespond with JSON only, in the exact shape from your instructions."
    )
    payload = {
        "model": MODEL,
        "messages": [
            {"role": "system", "content": RUBRIC},
            {"role": "user", "content": user},
        ],
        "stream": False,
        "format": "json",
        "options": {"temperature": 0.1, "num_ctx": 32768, "num_predict": 2500},
    }
    req = urllib.request.Request(
        OLLAMA_URL.rstrip("/") + "/api/chat",
        data=json.dumps(payload).encode("utf-8"),
        headers={"Content-Type": "application/json"},
        method="POST",
    )
    try:
        with urllib.request.urlopen(req, timeout=TIMEOUT) as resp:
            body = json.loads(resp.read().decode("utf-8"))
    except (urllib.error.URLError, OSError) as exc:
        print(
            f"error: cannot reach Ollama at {OLLAMA_URL} ({exc}). "
            "Is Ollama running on this machine?",
            file=sys.stderr,
        )
        sys.exit(2)
    content = body.get("message", {}).get("content", "")
    try:
        return json.loads(content)
    except json.JSONDecodeError:
        m = re.search(r"\{.*\}", content, re.DOTALL)
        if m:
            try:
                return json.loads(m.group(0))
            except json.JSONDecodeError:
                pass
    print("error: model reply was not parsable JSON. Raw reply:", file=sys.stderr)
    print(content[:2000], file=sys.stderr)
    sys.exit(2)


# =====================================================================
#  MAIN
# =====================================================================


def main(argv):
    ref = argv[1] if len(argv) > 1 else None
    repo = repo_root()
    diff, files = get_diff(repo, ref)
    scope = "uncommitted changes vs HEAD" if not ref else f"range {ref}"

    if not diff.strip():
        print(f"SCORE: 10.0/10  (gate {GATE}) - PASS "
              f"(no changes in {scope}; nothing to review)")
        return 0

    symbols = changed_symbols(diff)
    context = caller_context(repo, symbols)
    digest = brief_digest(repo)
    result = ask_model(cap_diff(diff), files, context, digest)

    try:
        score = float(result["score"])
    except (KeyError, TypeError, ValueError):
        print(f"error: model reply had no numeric score: {result!r}"[:500],
              file=sys.stderr)
        return 2
    score = max(0.0, min(10.0, score))
    passed = score >= GATE

    print(f"SCORE: {score:.1f}/10  (gate {GATE}) - {'PASS' if passed else 'FAIL'}"
          f"  [{scope}; {len(files)} file(s), {len(symbols)} symbol(s) traced]")
    summary = str(result.get("summary", "")).strip()
    if summary:
        print(f"Summary: {summary}")
    issues = result.get("issues") or []
    if issues:
        order = {"critical": 0, "major": 1, "minor": 2}
        issues.sort(key=lambda i: order.get(str(i.get("severity", "minor")).lower(), 3))
        print(f"Issues ({len(issues)}):")
        for issue in issues:
            sev = str(issue.get("severity", "minor")).lower()
            loc = str(issue.get("file", "?"))
            if issue.get("line"):
                loc += f0000000000000000000000000000(f"GATE: FAIL - {score:.1f} < {GATE}. Fix every issue above and re-run.")
    return 0 if passed else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
