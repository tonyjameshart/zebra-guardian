# Zebra Guardian — UX and codebase re-evaluation

2026-12-09, at Tony's direction: "Re-evaluate entire UX and
codebase for improvement in accomplishment of goals."

Judged against why the app exists: Tony has celiac; his family
lives with CVID, Yao syndrome, Long COVID, POTS and more; no
existing app fit their needs. The user is a rare-chronic-illness
household, often logging while unwell, foggy, or one-handed.

Evidence base: v31 code at HEAD 9665402 (135 lib files,
56,685 lines incl. 15,472 generated; 95 test files, 16,732
lines, 685 tests green, analyze clean), the Dec 6 scenario
assessment, Gaila's mockups + evaluation (Dec 7), and the
Dec 9 work (voice, 24h card, History, pricing removal).

## What is working (keep, do not churn)

- **Logging never loses words** is now real end to end:
  continuous voice that parses the full transcript only after
  Stop, unfinalized segment words banked, result card after
  every save, editable last-24-hours verification card,
  History with search/edit, type-ahead symptom search.
- **Doctor value**: Daily/Doctor reports carry Pain, Bristol
  and notes; Visit Prep; providers + appointments; FHIR and
  CSV export unlocked for everyone; data local-first, export
  never gated.
- **Canon discipline**: real nav (Today/Log/Pantry/Insights/
  Care), real scales (severity 1–5, Pain 1–10, Bristol 1–7),
  EN/ES parity enforced by tests, no pricing/tier language.
- **Code health**: zero TODO/FIXME, no print() in lib, colors
  come from theme tokens (only scale/stool pickers hard-code,
  where color IS the data), contrast pinned by test.

## UX findings

1. **No sleep/rest logging** (severity: high for goal-fit).
   Long COVID and POTS management turns on rest and pacing;
   the scenario test flagged it Dec 6 and it is still open.
   Effort: medium (schema + quick log + report row).
2. **No start/end time or backdating for most entries**
   (high). Flares are episodes, not instants; logging late is
   the normal case when unwell. Effort: medium.
3. **Voice severity "6/10" becomes 3/5** (medium). The parser
   halves instead of mapping 6/10 → 3/5 is arithmetically
   right but reads wrong to the speaker; show what was heard
   and what was stored side by side on the result card.
   Effort: small.
4. **Unparsed remainder is invisible** (medium). Words the
   parser could not use should be shown, not silently dropped
   from the chips (the transcript itself is kept). Effort:
   small.
5. **Onboarding and Today above-the-fold** (medium). The
   naive no-scroll test still finds primary actions below the
   fold on first run. Effort: small–medium.
6. **Pantry units and meds "add another"** (low). Friction
   items from the scenario test. Effort: small each.
7. **Gaila adaptation adopted Dec 9**: lavender palette, deep
   purple headings, dark-purple selected chips/nav pill, very
   rounded cards. Rejected from her mockups: center-+ nav,
   invented names, 0–10 severity slider, invented Insights
   blocks (weather/lag/payoff — no data behind them), armored
   Zara on Today, free-forever copy, Flare Mode medical
   content. Her layout instincts (one-tap grid, recent logs,
   greeting card) match what the app already does; the Log
   Hub grid is worth comparing tile-for-tile next pass.

## Codebase findings

1. **Dormant billing** (medium): plus_page, billing_service,
   entitlement tiers and their strings/tests remain,
   unreachable. Delete once cost is decided; until then it is
   dead weight that still compiles and tests. Effort: small.
2. **Entitlement flags** `kForceLifetimeEntitlement` and
   `kPacksFreeForNow` ON (release gate): correct for
   development, must be a checklist item before any public
   build. Effort: trivial, but blocking.
3. **Large files**: log_repository 2,012 lines, scan_page
   1,161, today_page 1,064, universal_import 1,048,
   quick_note 998. Workable, but repository splitting
   (by entry type) would cut merge risk. Effort: medium.
4. **app_language 4,118 lines** single file: EN/ES parity is
   test-enforced, which is the right guard; splitting by
   feature is optional. Effort: medium, low payoff.
5. **Test quality**: 685 tests, behavior-level, contrast and
   localization guards are genuinely valuable. Gaps: no
   golden/screenshot tests (design regressions are eyeball-
   only), no performance test on S26-class hardware, voice
   tested only through fakes (real recognizer behavior is
   on-glass only). Effort: medium.
6. **iOS readiness**: Flutter codebase is portable; gates are
   Apple Developer fee (Tony's approval), signing, and
   on-device voice/widget differences. No code blocker found.
7. **Health Connect / Apple Health import**: absent. For
   POTS/Long COVID households, heart-rate and sleep import
   would materially serve the goal. Effort: large.

## Prioritized improvement list (Tony picks)

| # | Item | Goal served | Effort |
|---|------|-------------|--------|
| 1 | Sleep/rest quick log | Pacing, Long COVID/POTS | Medium |
| 2 | Backdate + start/end on entries | Flare truth, late logging | Medium |
| 3 | Result card shows heard vs stored severity + unparsed words | Never loses words | Small |
| 4 | Onboarding/Today above-the-fold pass | First-run, foggy users | Small–medium |
| 5 | Delete dormant billing when cost decided | Code health | Small |
| 6 | Golden screenshot tests for main screens | Design regression guard | Medium |
| 7 | Health Connect import (HR, sleep) | POTS/Long COVID depth | Large |
| 8 | Repository split by entry type | Maintainability | Medium |

foxysteve was separately asked for an outside codebase
analysis and has not replied; their view would still help on
architecture and best practice, but nothing above waits on it.
