# Zebra Guardian — DESIGN.md

> Drop this file in a project root and tell any AI agent: “Build it in the
> Zebra Guardian design language in DESIGN.md.” Token, rule, and rationale
> live in the same file.
>
> **Sources:** app theme tokens from `lib/theme.dart` via FigCraft UI spec
> 2026-12-11 (v32, commit ca54958) — `zebra-guardian-ui-spec.json`, README,
> 15 screen SVGs. Values marked **[sourced]** are exact from those files.
> Values marked **[proposed]** are new proposals by Ari, 2026-12-15, for
> Tony's approval — do not treat them as shipped.
>
> **Repo copy:** copied 2026-12-15 to
> `D:\code\Mobile_Apps\flutter_app\Zebra_Guardian\DESIGN.md` (no prior file,
> no backup needed; SHA-256 verified identical). Commit it with the app.
> FigCraft companion: `ui-fig-2026-12-11/zebra-guardian-v32-ui.figcraft`
> (+ `.fig` export) — UI deliverables ship native `.figcraft` first.

---

## 1. Visual Theme & Atmosphere

**Calm lavender, deep-purple ink, peach warmth. A kind knight, not a clinic.**

- Mood: soft, rounded, reassuring; serious about data, gentle about people.
  The user may be in pain, foggy, or one-handed — the UI must feel like it
  is helping, never grading.
- Mascot: **Zara the zebra knight** — kind, courageous, protective. Zara
  appears in onboarding, empty states, and encouragement moments; she never
  blocks the first screenful of a logging form.
- Zebra stripes are the identity accent: thin stripe dividers, stripe
  underline under headings, “Stripes” condition packs. Stripes are black/
  white or deep-purple/lavender — never rainbow, never noisy behind text.
- Density: low. One primary action per screen, generous whitespace, cards
  instead of tables on phone. If it needs scrolling to find Save, it is wrong.
- Founding story (public copy): built because the founder has celiac disease
  and his family lives with rare chronic illnesses and no app fit their
  needs. **Never name family members or assign conditions to individuals**
  in public UI, website, or pamphlets.
- Language: plain, warm, short. EN and ES are first-class equals — every
  string, layout, and screenshot exists in both (see §8 Spanish expansion).

## 2. Color Palette & Roles

### Light — Lavender / Lavanda (default) **[sourced]**

| Token | Hex | Role |
|---|---|---|
| `paper` | `#F3EFFF` | App background |
| `surface` | `#FBFAFF` | Nav pill, raised surfaces |
| `white` | `#FFFFFF` | Card fill |
| `container` | `#E9E2FD` | Selected nav tab, tonal containers |
| `sage` (lavender) | `#DDD0FA` | Chips, avatar disc, soft fills |
| `outline` | `#B7A6E8` | Card borders, dividers |
| `ink` | `#2E1065` | Body text, app title |
| `deep` | `#5B21B6` | Headings, selected chips, nav labels (active) |
| `primary` | `#6D28D9` | Primary buttons (Voice, Save), FAB |
| `peach` | `#FDE8D7` | Warm accent fills, flare/encouragement cards |
| `peachText` | `#B45309` | Text/icons on peach |
| `muted` | `#6B5B95` | Inactive nav labels, secondary text **[sourced from SVGs]** |

Pairings are WCAG AA per `theme.dart` **[sourced]**. White text only on
`primary`/`deep`. Never `peachText` on `paper` for body copy; never
`outline` as text.

### Dark **[proposed — no dark tokens in sourced files]**

| Token | Hex | Role |
|---|---|---|
| `paper-dark` | `#1B1035` | Background (deep-purple night, not pure black) |
| `surface-dark` | `#2A1B4D` | Cards, nav pill |
| `container-dark` | `#3B2780` | Selected tab, tonal fills |
| `ink-dark` | `#F3EFFF` | Primary text (= light `paper`) |
| `muted-dark` | `#C4B5FD` | Secondary text |
| `primary-dark` | `#A78BFA` | Primary buttons (dark text `#2E1065` on it) |
| `peach-dark` | `#4A2C14` | Warm accent fill; text `#FDE8D7` |

Verify AA contrast before shipping any dark pairing.

### Semantic **[proposed, align with shipped Bristol/Pain colors in code]**

- Pain 1–10: gradient sage → peach → deep rose, always with the number
  printed — color never carries meaning alone.
- Bristol 1–7 (+9): shipped color chips **[sourced as existing]**; keep
  exact code values, always paired with number + label.
- Severity heatmap (History, 30-day): lavender intensity scale; unlogged
  days are **hollow** outlines **[sourced]** — hollow means “no data”,
  never zero severity.
- Success: deep purple check + “Saved ✓” — no green confetti.
- Danger/delete: muted rose **[proposed `#BE3455`]** with confirm dialog;
  destructive actions are never the primary button.

### Website & print variants

- Website (zebraguardian.app): same Lavender palette, `paper` background,
  `deep` headings, `primary` links/buttons, peach callout cards. Demo must
  look identical to the app — no demo-only screens or wording.
- Print pamphlets/reports: white paper, `ink` text, `deep` headings,
  lavender table headers (`container`), peach highlight boxes. Reports must
  print complete: Pain, Bristol, notes included; nothing clipped at page
  edges; check what the printed page loses, not just the screen.

## 3. Typography

| Role | Font | Size / weight | Source |
|---|---|---|---|
| Headings | **Baloo 2** | 28/700 screen title, 20/700 app title | **[sourced]** |
| Body / UI | **Nunito** | 15–17, 500–700 | **[sourced]** |
| Nav labels | Nunito | 12, 700 active / 500 inactive | **[sourced]** |
| Primary button | Nunito | 17/700 | **[sourced]** |
| Caption / meta | Nunito | 13/500, `muted` | **[proposed]** |
| Report/print body | Nunito | 11–12pt, 1.4 line height | **[proposed]** |

Rules:
- Baloo 2 is for headings and Zara moments only — never body, never data.
- Minimum body size 15 on phone; support system large-text scaling without
  clipping (test at 200%).
- Numbers that matter (Pain, Bristol, severity, times) are tabular, large,
  and never abbreviated away.
- Spanish strings run ~20–30% longer: buttons and chips wrap or grow,
  never truncate with ellipsis (see §8).

## 4. Components

### Navigation **[sourced]**
Floating pill bottom nav, 5 tabs: **Today / Log / Pantry / Insights / Care**.
Pill: `surface` fill, `outline` stroke, radius 32, inset 16, height 68.
Selected tab: `container` fill radius 24, `deep` label 700. Back from
sub-screens returns to Log hub where the paths diagram says so.
Widget deep-links (1×1 Symptom, 2×2 Quick Log, 4×2 Log) land on the same
screens as in-app taps — no widget-only UI.

### Voice capture — the signature component
- **Large voice button**, full-width pill, `primary`, min height 56
  **[sourced 56]**, label “🎙 Voice log” / “🎙 Registro por voz”.
- Voice **opens listening** and keeps listening until **Stop** is pressed.
  Recognize **all words first**; parse the full transcript only after Stop.
  **Never lose words** — transcript card shows everything heard, live.
- If nothing was caught, say so plainly (“didn't catch that”) — never
  silent failure, never a blank result.
- Type-ahead text field is front and center beside voice — voice is an
  addition, never the only door.

### Result card (after every save) **[sourced]**
“Saved ✓”, severity as “4/5”, factors on their own line, **all picked items
listed**, Edit / Done actions. The user must be able to verify exactly what
was stored without hunting.

### Last-24-hours card **[sourced]**
After saving and on Log hub: “Last 24 hours — tap to edit”, all entry types
(symptoms, Pain, Bristol, meals, medications), newest first, edit-in-place,
confirmed delete, correction note visible on edited entries. Reports use
corrected values.

### History **[sourced]**
Named History tile on Log tab; search, day-grouped entries, 30-day severity
heatmap (hollow = unlogged), same shared edit dialogs, EN/ES throughout.

### Cards & chips **[sourced]**
Cards: white, radius 20, `outline` stroke, padding 16–20. Chips (Symptom,
Meal, Medication, Vitals, Flare, Quick note; Pain 1–10; severity): `sage`
fill, `deep` text when selected, min height 48 **[proposed floor]**.
Empty states are purposeful (Zara + one clear next action), never blank
screens or dead space.

### Forms
- Type-ahead symptom search; meal type follows time of day; gluten-free
  never defaults ON.
- Care: manual provider + appointment entry, care-team tap-to-pick,
  next-appointment card, Visit Prep one-page summary.
- Every Daily Report row is editable.

### Buttons & targets (tremor-friendly)
- **Minimum touch target 56×56 [proposed floor; voice button sourced at 56
  height]** — larger than platform minimums, on purpose: users may have
  tremor, pain, or one hand free. No target under 48 ever.
- Primary action full-width or thumb-reachable; destructive actions far
  from primary, always confirmed.
- No precision gestures required: no swipe-only actions, no long-press-only
  features; every gesture has a visible button equivalent.

## 5. Layout & Spacing

- Phone frame reference 390×844 **[sourced]**; screen margin 16–20
  **[sourced 20 in SVGs]**.
- Spacing scale **[proposed]**: 4 / 8 / 12 / 16 / 24 / 32. Card gap 16.
- Card radius 20, pill radius 28–32 **[sourced]**; nothing sharp-cornered
  except print tables.
- One primary action per screen, above the fold; naive no-scroll test:
  a first-time user must complete the main task without scrolling.
- Website: max content width ~1100px **[proposed]**, same card/nav language,
  real app screenshots only.
- Pamphlet: A4/Letter, margins ≥ 18mm **[proposed]**, one idea per panel,
  QR + short URL, EN and ES editions with identical layout.

## 6. Depth & Elevation

- Flat and soft: depth comes from `paper` → white card → `outline` stroke,
  not heavy shadows. **[proposed]** shadow only under nav pill and dialogs:
  `0 8px 24px rgba(46,16,101,0.14)`.
- Selected = tonal fill (`container`/`sage`), not elevation lift.
- Dialogs/sheets: white, radius 20 top, `ink` text, one primary action.
- Print: no shadows; borders and tint blocks only.

## 7. Do / Don't

**Do**
- Keep words: full transcript visible, result card after every save,
  editable last 24 hours, findable History.
- EN/ES parity in every screen, string, screenshot, and test.
- Large targets, large text, AA contrast, meaning never by color alone.
- Zara warm and brave; stripes as quiet accent; peach for encouragement.
- Real screenshots on website/stores; demo identical to app UI.
- Data never hostage: export always reachable, corrections visible.

**Don't**
- No cost, plan, or lifetime-access claims anywhere — app, website,
  pamphlets, listings. Cost is undetermined; say nothing.
- No invented medical content: no dosing, no diagnosis, no treatment
  advice. Flare dosing stays held until Tony decides.
- No family names or per-person conditions in public copy.
- No demo-only screens/wording; no fake data presented as real.
- No small targets, swipe-only actions, truncated Spanish, or blank
  empty states.
- No other businesses on zebraguardian.app — Zebra Guardian only.
- Never shrink Zara into a corner decoration on data screens, and never
  let her block a form.

## 8. Responsive Behavior

- Phone first (390×844 reference); tablet/web widen cards into 2 columns,
  nav pill stays, content max-width holds line length readable.
- Large-text / accessibility scaling to 200% without clipping or overlap;
  test voice, result card, and History at largest size.
- **Spanish expansion:** design every button, chip, tab, and card for
  +30% text length. “Voice log” → “Registro por voz”; “Last 24 hours” →
  “Últimas 24 horas”. Layouts wrap/grow; truncation is a bug. Screenshot
  QA in both languages before release.
- Dark mode: §2 proposed tokens; charts/heatmap re-checked for contrast;
  Zara artwork has a dark-safe variant (no white box behind her).
- Print: reports reflow to paper, headers repeat, Pain/Bristol/notes never
  split from their day; pamphlets keep EN/ES pagination identical.

## 9. Agent Prompt Guide

Copy-paste starters for any agent (Kepler, Gaila, ZG-Dev, cloud):

> “Build [screen/feature] for Zebra Guardian using DESIGN.md: Lavender
> palette (paper #F3EFFF, ink #2E1065, primary #6D28D9, deep #5B21B6,
> peach #FDE8D7), Baloo 2 headings, Nunito body, radius-20 white cards,
> floating pill nav (Today/Log/Pantry/Insights/Care). Voice button large,
> opens listening, parse only after Stop, never lose words. Result card
> after save; editable last-24-hours; History findable. EN/ES parity,
> Spanish +30% room. Targets ≥56, AA contrast, meaning never by color
> alone. No cost/plan claims, no medical dosing/diagnosis, no family
> names in public copy. Zara the zebra knight in empty states only.
> Deliver UI as native .figcraft + .fig export; verify by execution and
> screenshot in EN and ES before claiming done.”

**Acceptance checklist (every UI change):**
1. Voice: opens listening, Stop parses full transcript, no lost words,
   “didn't catch that” on empty.
2. Save → result card lists everything picked; last-24h editable; History
   finds it; report shows corrected values incl. Pain/Bristol/notes.
3. EN + ES screenshots, large-text pass, targets ≥56, AA contrast.
4. Probes clean: no cost/plan claims, no legacy domain, no off-brand links.
5. Naive no-scroll test passed; printed report loses nothing.
6. Evidence attached: exact paths, test counts, screenshots — no
   completion claim without fresh verification.

---

*Zebra Guardian DESIGN.md v1 — Ari, 2026-12-15. Sourced tokens: FigCraft
UI spec 2026-12-11 (v32). Proposed tokens labeled inline; Tony approves
before they ship. Next: copy to app repo root when Kepler returns.*
