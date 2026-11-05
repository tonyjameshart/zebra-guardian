# Zebra Guardian: development notes

Started 2026-10-27 by Cosmo at Tony's direction. One app for the chronic
illness community, with focus on the rare-disease ("zebra") community:
the diagnosis journey, day-to-day management of care, and the challenge
of living with these illnesses.

Product plan: \~/workspace/zebra-guardians/product-plan-versatile-app-2026-10-27.md
(also in Drive, "Cosmo designs"). Competitive analyses beside it.

## Architecture

* lib/core/models: storage-agnostic log entry models (symptom, meal,
medication), JSON serializable.
* lib/core/patterns: on-device pattern detector and symptom categorizer,
generalized from the GG\_PRO engine characterized by tests on 2026-10-26.
The categorizer deliberately fixes GG\_PRO's exact, case-sensitive
matching.
* lib/features: today / log / insights / care / pantry shells; packs
(condition\_pack.dart, 8 packs as of 2026-11-01); evidence
(doctor\_report.dart markdown, doctor\_report\_pdf.dart PDF,
fhir\_export\_service.dart); medications (schedule pack); theme tokens
in lib/theme.dart with the zebra mascot in lib/theme/zebra\_mascot.dart.

## Next build steps, in order

1. Persistence: Drift + SQLCipher following the GG\_PRO pattern, behind
the core models. Encrypted from day one, not bolted on later.
2. Logging flows: 10-second symptom log (severity chips), meal log with
barcode scan, med log. Wire the Log page chips to real entry.
3. Insights: run the detector over stored entries; weekly pattern
postcard; flare cards (plan addendum, 2026-10-27).
4. Evidence: Doctor Report rendering to PDF; FHIR R4 export ported from
the GG\_PRO FhirExportService (branch cosmo/hardening-2026-10-26).
5. Health Connect sync (Android), then HealthKit with the iOS build.
6. Play closed test: 12+ testers for 14 days before production.

## Progress log

- 2026-11-03: v14 (1.1.0+14). Four tiers, in priority order.
  (1) FigCraft design pass: the four designed screens (Today, Scan,
  Pantry, Profile) applied to the Cute and Soft theme with real data:
  Today gets the header streak pill (days since last logged gluten
  slip, from StreakCalculator.daysSinceLastGlutenSlip), terracotta
  Scan card, meals/check-ins/pantry count cards, next-med card with
  time only, Quick Log pill row, mustard Repeat Last Meal card;
  Scan gets the viewfinder frame, product card, and a verdict card
  colored by verdict (Contains terracotta, Caution mustard,
  no-listed sage) with the check-the-package line standing; Pantry
  gets search, real inventory facet chips (low stock, expiring,
  scanned, by hand), status pills, and a Running Low card from real
  quantities; Profile is reordered to the design (allergy profile
  card, terracotta Plus card with the real v13 prices, pack rows
  with Active/Plus pills, theme card, Doctor Report and encrypted
  backup cards). The bottom nav is now a floating white pill with a
  terracotta active dot; the app keeps its five destinations (the
  design's four tabs had no Log, Insights, or Care screens).
  (2) Home-screen widgets integrated from the staging suite:
  ZebraWidgetSnapshot (lib/features/widget/) computed from meals(),
  watchTodayData(), and pantryItems(), published via home_widget on
  data change and app resume; Android providers for 1x1 Scan, 2x1
  streak strip, 2x2, and 4x2 Dashboard; taps route through the
  zebraguardian:// deep links (recipes aliases to Pantry). Privacy
  rule stands: times and counts only on glanceable surfaces.
  (3) Voice input: speech_to_text 7.3.0 behind SpeechInputService
  (lib/features/voice/), one reusable VoiceTextField with a mic
  suffix button; adopted in Log (foods, medication name and dose),
  Pantry search, Profile custom allergen, Scan manual barcode, and
  the recipe form. On-device recognition preferred with one fallback
  retry; the app stores no audio. Unavailable recognition leaves a
  normal keyboard field plus one plain message.
  (4) Wear OS module (android/wear, bundled via wearApp so the phone
  APK carries it to the paired Galaxy Watch5): Tile (streak, next
  med time, one-tap GF meal / Med taken), watch-face complication
  (streak), Quick-Log app on Data Layer path /zg/quicklog, drained
  by ZebraWearBridge through LogRepository; symptom and voice
  actions open the phone Log page rather than guessing. Known gap,
  stated plainly: a watch tap with no phone connection is lost (no
  on-watch queue yet). Apple WidgetKit/watchOS counterparts remain
  staged, uncompiled.

- 2026-11-02: Pink mascot artwork (v6). At Tony's direction the
  zebra's muzzle and inner ears are now a soft pink, and the
  storybook zebra also has dark brown hooves matching the outline
  (the knight already had them; the icon is head-only). All three
  artworks were reprocessed the same way as the rounds before:
  storybook and knight trimmed, resized to 720 px wide, and
  palette-optimized at the same asset paths; the launcher icon was
  rebuilt from the pink head artwork with the same full-bleed
  flood-fill/smear method (master at repo root; Android legacy +
  adaptive and all 15 iOS icons regenerated; adaptive background
  cream re-sampled from the new artwork as #FFE8BB). Analyzer
  clean and the full suite green.
- 2026-11-02: Mascot artwork + refactor pass. The mascot is now
  bundled artwork, not code-drawn: Cute and Soft shows the storybook
  zebra (assets/mascot/zebra_mascot.png), Retro Fantasy shows the
  armored pixel-knight zebra (assets/mascot/zebra_knight.png), and
  Clinical Clean shows no mascot at all (ZebraMascot collapses to a
  zero-size box under that theme; cards and empty states begin with
  their text). Both images were resized to 720 px wide and
  palette-optimized (storybook 640,343 to 55,903 bytes; knight
  979,443 to 172,000 bytes) and are precached at startup so theme
  switches do not flash. Analyzer clean and the full suite green.
  Checked and deliberately left alone: the pages' eager ListViews
  (list sizes are a day's entries or a pantry shelf, and pages mix
  headers, actions, and items, so builders would be churn without
  payoff), and a duplication scan (repeated lines are generated
  Drift code and one-line layout idioms; no shared-widget
  extraction was worth the risk this round).
- 2026-11-02: App icon: custom zebra-head launcher icon from Tony's approved artwork. Full-bleed 1024x1024 master (app-icon-master.png, repo root): the source art's rounded-corner white exterior was flood-filled and edge-smeared to the sampled cream (#FFE9B8) so the shipped icon has no white corners. Android: legacy mipmaps (mdpi-xxxhdpi) regenerated from the master, plus an adaptive icon (mipmap-anydpi-v26/ic_launcher.xml) with the head as @mipmap/ic_launcher_foreground on @color/ic_launcher_background (#FFE9B8). iOS: all 15 AppIcon.appiconset PNGs regenerated from the same master (RGB, no alpha); Contents.json filenames unchanged and still matching.
- 2026-11-01: Nine-item build day (each its own commit, analyze clean
and full tests passing at every step; tests grew 37 to 93).
Checkpoint 6e417dc first committed previously uncommitted work found
in the tree (an earlier FHIR export, pattern category summaries, OFF
timeout handling). Then: (1) POTS and MCAS packs, vitals logging with
body position (schema v3), histamine trigger watchlist wired into
factor logging (052bcb8). (2) On-device PDF Doctor Report with preview,
print, and share (eb1730d). (3) Encrypted backup and restore:
PBKDF2-HMAC-SHA256 (120k) plus AES-GCM, ZGBK format header, decrypt
and validate fully before any write (eb375eb). (4) Pantry module with
quantities, expiry, scan-to-pantry, and label verdicts (schema v4)
(c149166). (5) Theme system: design tokens in lib/theme.dart, three
pre-installed themes (Cute and Soft, Retro Fantasy, Clinical Clean),
original zebra mascot drawn in code per theme, onboarding theme choice
with previews, Settings picker in Profile (schema v5, 59fac36).
(6) Medication pack from GG_PRO: schedules with times of day and a
per-med gluten-status flag, Today due list, taken/skipped logging
(schema v6) (bcd077f). (7) Condition catalog packs from the GG_PRO
catalog: CVID, EDS, mastocytosis, Marfan, Loeys-Dietz, deepening for
celiac, POTS, MCAS, EN and ES symptom labels (67d0935). (8) Insights
engine pack: trigger correlation, exposure confidence scorer (weights
0.4 ingredients / 0.3 timing / 0.2 tags / 0.1 history, high at 0.7),
symptom cluster detector, treatment effectiveness analyzer, all
surfaced as candidate findings (6c039ee). (9) FHIR R4 export replaced
with the GG_PRO hardening-branch mapping: de-identified collection
Bundle, anonymous patient id "zebra-guardian-user", urn:uuid fullUrls,
flare Conditions at severity 4+, candidate finding observations; the
GG_PRO Bristol mapping is dormant until a Bristol log type exists
(cba6671).
- 2026-10-28 (evening): Upgrade pass, Tony's direction ("seems flat,
not fully there"): design system + dashboard, allergy profile, barcode
scanning with label verdicts. New: lib/theme.dart (warm Material 3 on
the sage seed, light + dark, spacing scale); Today is a dashboard
(greeting, streak, scan card, quick-log row, favorites, repeat-last
meal, pattern teaser, friendly first-run state); a Scan FAB on every
tab opens the scanner (mobile_scanner) with manual barcode entry.
Barcode lookup is the app's one network call: Open Food Facts, barcode
digits only, results cached in the encrypted store (schema v2 adds
AllergyProfiles, ProductCache, Favorites with a proper migration).
The verdict engine (lib/features/scan/verdict_engine.dart) reports
label information only: contains / caution / no listed allergens found,
and missing data always lands on caution, never on clean. Allergy
profile (gluten + wheat default for the celiac pack, 10 catalog
allergens plus custom entries) drives scanner verdicts and a meal-log
heads-up. Insights gained a last-7-days bar view and finding cards.
Dependencies added: mobile_scanner, http. Tests grew from 12 to 35
(verdict engine, OFF parser fixtures, profile/cache/favorites
round-trips, streak math).
- 2026-10-28: Steps 1 and 2 done, step 3 wired. Drift + SQLCipher
persistence is live (lib/core/database: app_database, db_key_store,
log_repository); the Log tab writes symptoms, meals, and medications
to the encrypted store; Today lists today's entries with delete;
Insights runs the detector over stored entries; Care builds the
Doctor Report from the store. Verified on the emulator end to end,
including a live log entry. Analyze clean; 12 tests passing.
- Toolchain: Android Studio's bundled Java is 25, which Gradle 8.14
cannot run on. A standalone Temurin JDK 21 lives at D:\jdk21 and
Flutter is pointed at it (flutter config --jdk-dir). GG_PRO shares
Gradle 8.14 and will need the same JDK for its next build.
- SQLCipher on sqlite3 v3: sqlcipher_flutter_libs 0.7 is an empty
shim and does nothing. Real encryption comes from the pubspec
hooks.user_defines setting (sqlite3 source: sqlcipher), with the key
applied via PRAGMA key at open. The app checks PRAGMA cipher_version
at startup and refuses to open the store if SQLCipher is inactive;
the on-disk header was verified non-plaintext. Worth checking
whether GG_PRO's store is actually encrypted under its current
lockfile, because it relies on the same shim-era pattern.

## Rules that do not bend

* Local-first. Data stays on the device unless the user exports it.
* Patterns are candidates for discussion, never a diagnosis, in code
comments, UI copy, and store listings alike.
* No medical advice. Flare cards are general information only.





### Upgrade Notes:

Flutter is already up to date on channel stable

Flutter 3.47.8 â€¢ channel stable â€¢ https://github.com/flutter/flutter.git

Framework â€¢ revision 737ba8f885 (5 days ago) â€¢ 2026-10-22 21:37:31 -0700

Engine â€¢ hash dfd2e6cb7d319db05e3bf1503f3e2ac60f6288a2 (revision cf636b1dfb) (4 days ago) â€¢ 2026-10-23 02:13:38.000Z

Tools â€¢ Dart 3.13.7 â€¢ DevTools 2.60.0

PS D:\\code\\Mobile\_Apps\\flutter\_app\\Zebra\_Guardian> flutter pub get

Resolving dependencies... 

Downloading packages... 

&#x20; clock 1.1.2 (1.1.3 available)

&#x20; cupertino\_icons 1.0.9 (2.0.0 available)

> matcher 0.12.20 (was 0.12.19)

&#x20; material\_color\_utilities 0.13.0 (0.13.1 available)

> meta 1.19.0 (was 1.17.0)

&#x20; stack\_trace 1.12.1 (1.12.2 available)

> test\_api 0.7.12 (was 0.7.10) (0.7.15 available)

> vector\_math 2.4.4 (was 2.2.0)

Changed 4 dependencies!

5 packages have newer versions incompatible with dependency constraints.

Try `flutter pub outdated` for more information.

Upgrading analysis\_options.yaml to exclude build and platform directories.

PS D:\\code\\Mobile\_Apps\\flutter\_app\\Zebra\_Guardian> flutter pub outdated

Showing outdated packages.

\[\*] indicates versions that are not the latest available.



Package Name              Current  Upgradable  Resolvable  Latest  



direct dependencies:     

cupertino\_icons           \*1.0.9   \*1.0.9      2.0.0       2.0.0   



dev\_dependencies: all up-to-date.



transitive dependencies: 

material\_color\_utilities  \*0.13.0  \*0.13.0     \*0.13.0     0.13.1  



transitive dev\_dependencies:

clock                     \*1.1.2   1.1.3       1.1.3       1.1.3   

stack\_trace               \*1.12.1  1.12.2      1.12.2      1.12.2  

test\_api                  \*0.7.12  \*0.7.12     \*0.7.12     0.7.15  



2 upgradable dependencies are locked (in pubspec.lock) to older versions.

To update these dependencies, use `flutter pub upgrade`.



1 dependency is constrained to a version that is older than a resolvable version.

To update it, edit pubspec.yaml, or run `flutter pub upgrade --major-versions`.

PS D:\\code\\Mobile\_Apps\\flutter\_app\\Zebra\_Guardian> flutter analyze     

Analyzing Zebra\_Guardian...                                             

No issues found! (ran in 4.2s)

PS D:\\code\\Mobile\_Apps\\flutter\_app\\Zebra\_Guardian> flutter doctor

Doctor summary (to see all details, run flutter doctor -v):

\[âˆš] Flutter (Channel stable, 3.47.8, on Microsoft Windows \[Version 10.0.28020.3292], locale en-US)

\[âˆš] Windows Version (Windows 11 or higher, 26H1, 2009)

\[!] Android toolchain - develop for Android devices (Android SDK version 37.0.0)

&#x20;   ! Some Android licenses not accepted. To resolve this, run: flutter doctor --android-licenses

\[âˆš] Chrome - develop for the web

\[X] Visual Studio - develop Windows apps

&#x20;   X Visual Studio not installed; this is necessary to develop Windows apps.

&#x20;     Download at https://visualstudio.microsoft.com/downloads/.

&#x20;     Please install the "Desktop development with C++" workload, including all of its default components

\[âˆš] Connected device (4 available)

\[âˆš] Network resources



! Doctor found issues in 2 categories.

- 2026-11-03: BCBI readiness pass (v7). At Tony's direction, the app
  was audited against what Brown's BCBI will evaluate for the RI
  Innovation Voucher (FHIR validation, pattern detection scoring,
  data standards). FHIR export v2: vitals now export as LOINC-coded
  Observations (8867-4 heart rate, 85354-9 BP panel) with UCUM units
  and body position; symptom severity is a structured component;
  skipped medications export as "not-taken"; findings carry hits /
  episodes / share components; a Provenance resource records the
  on-device generation. New research package: tidy de-identified
  CSV (no note text), a data dictionary CSV, and a data quality
  report (coverage, completeness, adherence), all offered from the
  Care page beside the Doctor Report and FHIR bundle. New detector
  evaluation harness: episode-level scoring against supplied ground
  truth labels (sensitivity, specificity, precision, F1) plus a
  parser for the 90-day synthetic dataset format. Gap analysis:
  ~/workspace/zebra-guardians/bcbi-readiness-2026-11-03.md.

- 2026-11-04: Demo builds (demo-build-spec.md). Two Android product
  flavors beside production: demoPublic (applicationIdSuffix .demo)
  and demoPrivate (.privatedemo); production gains a "production"
  flavor so every build now names its flavor. First-run seeder in
  lib/features/demo, gated by --dart-define=DEMO_SEED=public|private,
  imports the flavor's bundled seed asset (pubspec flavor-scoped, so
  production bundles none of it) through restoreAllData, sets the
  demo Lifetime entitlement, and skips onboarding. Public seed: the
  seed-42 Demo Patient 90 days (314 meals, 78 symptoms, 90 doses,
  severity identity map), 53 starter recipes from Tony's own
  materials, a 14-item starter pantry, and the Book 1 celiac
  resources directory (28 entries, Care page, demo flavors only).
  Private seed: generated on the PC by tool/generate_private_seed.py
  (modeled rotation: curries >= 2/week, bean dinner >= 1/week, no
  seafood, no mushrooms; same 0.55 ground truth; ONE daily medication
  slot with a generic placeholder label; the committed
  seed_private.json asset is an invented fixture placeholder, replaced
  at build time and restored after). The private seed is date-shifted
  at seed time so day 90 is the install day. Today carries the flavor
  banner ("DEMO: synthetic data" / the private banner). Seed tests in
  test/demo_seed_test.dart pin the counts, the severity histogram,
  and the detector's 7-of-10 findings against the sample Doctor
  Report. Version stays 1.1.0+17: the demo flavors are packaging of
  the shipped app, not a new release.
