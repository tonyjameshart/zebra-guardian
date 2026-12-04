# Zebra Guardian: development notes

Started 2026-10-27 by Cosmo at Tony's direction. One app for the chronic
illness community, with focus on the rare-disease ("zebra") community:
the diagnosis journey, day-to-day management of care, and the challenge
of living with these illnesses.

Product plan: \~/workspace/zebra-guardians/product-plan-versatile-app-2026-10-27.md (also in Drive, "Cosmo designs"). Competitive analyses beside it.

## Architecture

* lib/core/models: storage-agnostic log entry models (symptom, meal,
medication), JSON serializable.
* lib/core/patterns: on-device pattern detector and symptom categorizer,
generalized from the GG\_PRO engine characterized by tests on 2026-10-26.
The categorizer deliberately fixes GG\_PRO's exact, case-sensitive
matching.
* lib/features: today / log / insights / care shells; packs
(condition\_pack.dart, celiac flagship); evidence (doctor\_report.dart);
pantry (placeholder model, Phase 2 folds Celiac Pantry in here).

## Build-step status (updated 2026-12-04)

1. DONE - Persistence: Drift + SQLCipher, encrypted from day one (schema v12).
2. DONE - Logging flows: symptom / meal / medication / vital logging, voice-first with confirm-before-save.
3. DONE - Insights: pattern detector over stored entries, weekly digest, flare cards.
4. DONE - Evidence: Doctor Report PDF; FHIR export.
5. Roadmap, with user approval: Health Connect sync (Android), then HealthKit with the iOS build.
6. Roadmap: Play closed test: 12+ testers for 14 days before production (needs the owner's Play developer account and fee approval).

## Release checklist (public builds)

Tester builds deliberately ship with the billing bypass flags ON;
a public build must not. Before any public release build:

1. In `lib/features/billing/entitlement.dart`, set BOTH flags to false:
   - `kPacksFreeForNow` (every Stripe pack free)
   - `kForceLifetimeEntitlement` (every install reads as Lifetime)
   Update the pinned expectations in `test/release_flags_guard_test.dart`
   in the same commit - the suite fails loudly until the pin matches,
   which is the point. At startup the app also logs a debugPrint
   warning naming any flag still on (`releaseFlagWarnings()`).
2. Confirm the store product IDs exist in Play Console / App Store
   Connect before the build that sells them: `plus_yearly`,
   `lifetime`, and the per-Stripe products. Purchasing code is
   dormant until the stores have the products.
3. Bump the pubspec version (+build number) and record the new
   version in the progress log below.

## Progress log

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

## Progress log (continued)

- 2026-12-04 - Fresh-look audit (code, data, product/UX) and the fix-soon pass: Brave backup scan work committed; stale privacy comments corrected; release-flag guard added (checklist above + guard test + startup warning); 31 editor backup files deleted and gitignored; real migration test (v11 store upgraded to v12, data survives) and a pre-upgrade safety copy of the encrypted file before any version-bump migration; Today due-meds promotion and direct voice-log entry; symptom form first screenful reclaimed and disabled-Add contrast raised; Brave name-only banner on the verdict card; Insights payoff timeline stated plainly. Suite 590/590, analyze clean.
