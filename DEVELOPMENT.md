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
* lib/features: today / log / insights / care shells; packs
(condition\_pack.dart, celiac flagship); evidence (doctor\_report.dart);
pantry (placeholder model, Phase 2 folds Celiac Pantry in here).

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

Flutter 3.47.8 • channel stable • https://github.com/flutter/flutter.git

Framework • revision 737ba8f885 (5 days ago) • 2026-10-22 21:37:31 -0700

Engine • hash dfd2e6cb7d319db05e3bf1503f3e2ac60f6288a2 (revision cf636b1dfb) (4 days ago) • 2026-10-23 02:13:38.000Z

Tools • Dart 3.13.7 • DevTools 2.60.0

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

\[√] Flutter (Channel stable, 3.47.8, on Microsoft Windows \[Version 10.0.28020.3292], locale en-US)

\[√] Windows Version (Windows 11 or higher, 26H1, 2009)

\[!] Android toolchain - develop for Android devices (Android SDK version 37.0.0)

&#x20;   ! Some Android licenses not accepted. To resolve this, run: flutter doctor --android-licenses

\[√] Chrome - develop for the web

\[X] Visual Studio - develop Windows apps

&#x20;   X Visual Studio not installed; this is necessary to develop Windows apps.

&#x20;     Download at https://visualstudio.microsoft.com/downloads/.

&#x20;     Please install the "Desktop development with C++" workload, including all of its default components

\[√] Connected device (4 available)

\[√] Network resources



! Doctor found issues in 2 categories.

