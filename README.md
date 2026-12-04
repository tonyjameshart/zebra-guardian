# Zebra Guardian

A private, on-device health log for people managing celiac disease
and other chronic conditions: symptom, meal, medication and vital
logging (voice-first, with a confirm-before-save review), a barcode
scanner that reads food labels against the user's allergy profile
and gives an honest label-information verdict, a pantry, pattern
insights with plain confidence labels, and a clinician-ready Doctor
Report. No accounts, no cloud, no ads: the record lives in an
encrypted database on the phone and leaves it only when the user
exports it.

Condition packs are called **Stripes**. The base app (with the
celiac and long COVID Stripes) is free; other Stripes are planned
launch purchases. Purchasing is not live yet — see the release
checklist in DEVELOPMENT.md before changing any billing flag.

## Architecture

- Feature-first layout under `lib/features/`; shared code in
  `lib/core/` (models, Drift database, repository) and `lib/theme/`.
- Drift (SQLite) schema v12, encrypted with SQLCipher; migrations
  are purely additive. The app fails closed if the SQLCipher cipher
  is not active (`PRAGMA cipher_version` check at open).
- EN/ES throughout: every UI string lives in
  `lib/l10n/app_language.dart`, and string parity between the two
  languages is compiler-enforced.
- Network traffic is barcode digits only, to exactly two endpoint
  classes (Open Food Facts `barcode_lookup`, Brave `brave_backup_lookup`
  as a name-only fallback), each attempt written to the in-app
  privacy receipt.

## Flavors

| Flavor        | applicationId suffix | Purpose                              |
|---------------|----------------------|--------------------------------------|
| `production`  | (none)               | The real app.                        |
| `demoPublic`  | `.demo`              | Public demo with sample data.        |
| `demoPrivate` | `.privatedemo`       | Private demo build.                  |

Demo builds seed fictional sample data on first launch (production
never does) and are side-loadable next to production.

## Toolchain

- Flutter (stable) with **JDK 21** — Gradle 8.14 cannot run on
  Java 25, so do not use Android Studio's bundled JDK. On the dev
  PC a standalone Temurin 21 lives at `D:\jdk21`:
  `flutter config --jdk-dir=D:\jdk21`.
- SQLCipher comes from the pubspec `hooks.user_defines` sqlite3
  source override (`sqlcipher`); do not remove it — without it the
  database is plaintext and the startup cipher check will refuse
  to open it.

## Run, check, test

```sh
flutter run --flavor production
flutter analyze   # must be clean before every commit
flutter test      # full suite must pass before every commit
```

Repo discipline: small commits, one topic each, suite count cited
in the commit message, push to GitLab after each commit. See
DEVELOPMENT.md for the build history, the design rules the code
follows, and the release checklist.
