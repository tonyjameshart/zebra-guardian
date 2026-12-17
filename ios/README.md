# iOS notes (v41)

Android/iOS parity ruling (Tony, 2026-12-17): identical layout,
copy, flow and order on both platforms. Cupertino only where the
system requires it (permission prompts, share sheet, text
selection) — no iOS redesign. Where a feature genuinely differs,
the difference is labelled in the help copy ("Android: … /
iOS: …"), never silently different. The Zara bubble/sheet is the
reference implementation: same Material sheet, same order, a
platform chip naming the platform, labelled platform notes in
answers.

## Signing — placeholders, nothing faked

- `DEVELOPMENT_TEAM = ""` in the Runner configs is an intentional
  placeholder. Set the real Apple Developer team in Xcode
  (Signing & Capabilities) or CI; do not commit a guessed team id.
- `CODE_SIGN_STYLE = Automatic`, bundle id
  `com.zebraguardians.zebra_guardian` (must exist as an App ID in
  that team before archiving).
- `Runner/Runner.entitlements` is wired via
  `CODE_SIGN_ENTITLEMENTS` and is intentionally **empty**: no
  HealthKit, App Groups, iCloud, push, or Sign in with Apple in
  this build. Add an entitlement only with its feature.

## Info.plist

- Permission strings are top-level, once each: camera, photo
  library, microphone, speech recognition, location-when-in-use.
  Each maps to a feature that asks only when used.
- `CFBundleLocalizations` = en + es; permission strings are
  localized in `en.lproj`/`es.lproj` `InfoPlist.strings`, and
  `es` is a known region in the project.
- No `UIBackgroundModes`: nothing runs in the background (no
  background fetch, location, audio, or health delivery).
- `ITSAppUsesNonExemptEncryption = false` (standard/exempt
  crypto for the on-device store); re-verify at submission if
  the crypto surface changes.

## Privacy manifest

`Runner/PrivacyInfo.xcprivacy` is in the Runner Resources phase.
It declares no tracking; coarse location (opt-in weather,
rounded) and other data (barcode digits for the user-started
lookup) as app-functionality, not linked, not tracking; and the
required-reason APIs the app/plugin code uses in the app
container (UserDefaults `CA92.1`, file metadata `C617.1`).
The health log/photos/documents never leave the device except
through a user-tapped share/export, so they are not declared as
collected. At archive time, confirm each plugin's own manifest
is present in Pods (Apple requires manifests for listed SDKs);
revisit this file before enabling HealthKit, notifications,
widgets/App Groups, or in-app purchases.

## Backup exclusion (mirrors Android `allowBackup="false"`)

The SQLCipher DB (+ marker/pre-upgrade copies), `photos/`,
`documents/`, and export/backup files live in Documents;
plugin data may live in Application Support. iOS would copy
both into iCloud/device backups by default, so
`AppDelegate`'s `BackupExclusion.sweep()` sets
`isExcludedFromBackup` on both trees at launch and on entering
the background (under a background task). The manual
password-encrypted `.zgbak` file is the restore path, same as
Android. Caches/tmp are never backed up.

## App-switcher cover

`SceneDelegate` adds a native opaque cover on the
will-deactivate notification (before the app-switcher snapshot)
and removes it on activation. The Dart host renders the same
cover for Android recents. Resign-active also fires for
permission prompts/calls, so the cover briefly sits behind
those system sheets — privacy-first trade-off.

## Honest gaps (labelled in help copy, not faked)

- **HealthKit / Apple Health: not connected.** No entitlement,
  no usage strings, no plugin. Connections import is
  file/paste of an export on both platforms; Android wording
  names Health Connect, iOS wording says HealthKit is not
  connected yet. Wiring HealthKit needs: entitlement + App ID
  capability, `NSHealthShareUsageDescription` (and update
  string only if writing), a plugin or native bridge,
  PrivacyInfo health-data declaration, and help-copy updates.
- **Notifications: no scheduling on either platform yet.**
  Reminders are a saved medication preference. Android asks the
  notification permission at save (Android 13+ channel exists);
  iOS has no notification channel/permission ask. Wiring iOS
  needs `UNUserNotificationCenter` authorization + scheduling
  behind the existing `zebraguardian/notifications` channel
  contract, plus the same scheduler on Android.
- **Home-screen widgets: Android only.** No WidgetKit
  extension, no App Group entitlement. `home_widget` publishing
  is best-effort and its failures are already swallowed by the
  shell. Wiring iOS needs a widget extension target, App Group
  entitlement on both targets, `HomeWidget.setAppGroupId`, and
  a SwiftUI widget reading the same snapshot keys.
- **Background work: none.** No background modes, no BGTask.
  Weather/widget refresh happens in the foreground only.
- **Wear/watch:** Android Wear bridge only; no watchOS app.

## Verify on a Mac (not done on the Linux VM)

No Xcode/Flutter SDK was available where this was written.
Before shipping: `flutter build ios --no-codesign` (or archive
with the real team), confirm the privacy manifest and
`es.lproj` land in the bundle, run the app in Spanish and check
permission prompts, background the app and check the switcher
cover, and confirm a device backup excludes the app data.
