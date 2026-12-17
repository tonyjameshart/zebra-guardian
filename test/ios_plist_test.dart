import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// iOS project-file contract (v41): Info.plist permission keys
/// top-level and unique, Spanish declared and localized, privacy
/// manifest present and honest, entitlements empty (no HealthKit/
/// App Group/push claims ahead of features), signing placeholders
/// never faked. These read the project files directly; they run
/// anywhere `flutter test` runs, no Mac required.
void main() {
  String read(String path) => File(path).readAsStringSync();

  late String infoPlist;
  late String privacyInfo;
  late String entitlements;
  late String project;

  setUpAll(() {
    infoPlist = read('ios/Runner/Info.plist');
    privacyInfo = read('ios/Runner/PrivacyInfo.xcprivacy');
    entitlements = read('ios/Runner/Runner.entitlements');
    // The Xcode project may check out with CRLF line endings
    // (Windows); line endings are not part of the contract.
    project = read(
      'ios/Runner.xcodeproj/project.pbxproj',
    ).replaceAll('\r\n', '\n');
  });

  test('Info.plist: permission keys exactly once, location top-level', () {
    for (final key in [
      'NSCameraUsageDescription',
      'NSLocationWhenInUseUsageDescription',
      'NSMicrophoneUsageDescription',
      'NSPhotoLibraryUsageDescription',
      'NSSpeechRecognitionUsageDescription',
      'ITSAppUsesNonExemptEncryption',
    ]) {
      expect(
        '<key>$key</key>'.allMatches(infoPlist).length,
        1,
        reason: '$key must appear exactly once (not nested/duplicated)',
      );
    }
    // Location string is a sibling of the scene manifest, not
    // buried inside a scene configuration dict.
    expect(
      infoPlist.indexOf('NSLocationWhenInUseUsageDescription'),
      lessThan(infoPlist.indexOf('UIApplicationSceneManifest')),
    );
    // No feature claims ahead of implementation.
    expect(infoPlist, isNot(contains('NSHealthShareUsageDescription')));
    expect(infoPlist, isNot(contains('NSHealthUpdateUsageDescription')));
    expect(infoPlist, isNot(contains('UIBackgroundModes')));
    expect(infoPlist, isNot(contains('NSLocationAlways')));
  });

  test('Spanish declared and permission strings localized', () {
    expect(infoPlist, contains('<key>CFBundleLocalizations</key>'));
    expect(infoPlist, contains('<string>es</string>'));
    expect(project, contains('knownRegions'));
    expect(project, contains('\n\t\t\t\tes,\n'));
    final es = read('ios/Runner/es.lproj/InfoPlist.strings');
    final en = read('ios/Runner/en.lproj/InfoPlist.strings');
    for (final key in [
      'NSCameraUsageDescription',
      'NSLocationWhenInUseUsageDescription',
      'NSMicrophoneUsageDescription',
      'NSPhotoLibraryUsageDescription',
      'NSSpeechRecognitionUsageDescription',
    ]) {
      expect(es, contains('"$key"'), reason: 'es $key');
      expect(en, contains('"$key"'), reason: 'en $key');
    }
    expect(es, contains('cámara'));
    expect(project, contains('InfoPlist.strings in Resources'));
  });

  test('PrivacyInfo: no tracking, honest data + required-reason APIs', () {
    expect(privacyInfo, contains('<key>NSPrivacyTracking</key>'));
    expect(privacyInfo, contains('NSPrivacyCollectedDataTypeCoarseLocation'));
    expect(privacyInfo, contains('NSPrivacyAccessedAPICategoryUserDefaults'));
    expect(privacyInfo, contains('<string>CA92.1</string>'));
    expect(privacyInfo, contains('NSPrivacyAccessedAPICategoryFileTimestamp'));
    expect(privacyInfo, contains('<string>C617.1</string>'));
    // Health data stays on-device: not declared collected.
    expect(privacyInfo, isNot(contains('NSPrivacyCollectedDataTypeHealth')));
    // Wired into the Runner resources, not just sitting on disk.
    expect(project, contains('PrivacyInfo.xcprivacy in Resources'));
  });

  test('entitlements empty; signing placeholders not faked', () {
    expect(entitlements, isNot(contains('com.apple.developer.healthkit')));
    expect(entitlements, isNot(contains('application-groups')));
    expect(entitlements, isNot(contains('aps-environment')));
    expect(entitlements, isNot(contains('icloud')));
    expect(
      project,
      contains('CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements;'),
    );
    // DEVELOPMENT_TEAM is an empty placeholder in every Runner
    // config; a real team id is Tony's to set in Xcode/CI.
    final teams = RegExp(
      r'DEVELOPMENT_TEAM = ([^;]+);',
    ).allMatches(project).map((m) => m.group(1)).toList();
    expect(teams, isNotEmpty);
    expect(teams.every((t) => t == '""'), isTrue, reason: '$teams');
  });

  test('native privacy guards present in delegates', () {
    final appDelegate = read('ios/Runner/AppDelegate.swift');
    expect(appDelegate, contains('isExcludedFromBackup'));
    expect(appDelegate, contains('.documentDirectory'));
    expect(appDelegate, contains('.applicationSupportDirectory'));
    final sceneDelegate = read('ios/Runner/SceneDelegate.swift');
    expect(sceneDelegate, contains('willDeactivateNotification'));
    expect(sceneDelegate, contains('privacyCover'));
  });
}
