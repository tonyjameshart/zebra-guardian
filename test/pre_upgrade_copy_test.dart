import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:zebra_guardian/core/database/app_database.dart';

/// The pre-upgrade safety copy (fresh-look audit, 2026-12-04):
/// before a version-bump migration, the existing store file is
/// copied aside under the old version's name. These tests pin
/// the helper's contract against temp files.
void main() {
  late Directory dir;
  late File dbFile;
  late File marker;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('zg_pre_upgrade_');
    dbFile = File(p.join(dir.path, 'zebra_guardian.db'));
    marker = File(p.join(dir.path, 'zebra_guardian.db.schema-version'));
  });

  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  test('no store file, no copy', () async {
    final copy = await AppDatabase.makePreUpgradeCopy(
      dbFile: dbFile,
      versionMarker: marker,
      currentVersion: 12,
    );
    expect(copy, isNull);
  });

  test('store already at the current version, no copy', () async {
    await dbFile.writeAsString('ciphertext');
    await marker.writeAsString('12');
    final copy = await AppDatabase.makePreUpgradeCopy(
      dbFile: dbFile,
      versionMarker: marker,
      currentVersion: 12,
    );
    expect(copy, isNull);
  });

  test('older recorded version: copy lands under the old name', () async {
    await dbFile.writeAsString('v11-ciphertext');
    await marker.writeAsString('11');
    final copy = await AppDatabase.makePreUpgradeCopy(
      dbFile: dbFile,
      versionMarker: marker,
      currentVersion: 12,
    );
    expect(copy, isNotNull);
    expect(copy!.path, endsWith('.pre-upgrade-v11'));
    expect(await copy.readAsString(), 'v11-ciphertext');
  });

  test('no marker (pre-guard install): copy lands under unknown, once',
      () async {
    await dbFile.writeAsString('original-bytes');
    final copy = await AppDatabase.makePreUpgradeCopy(
      dbFile: dbFile,
      versionMarker: marker,
      currentVersion: 12,
    );
    expect(copy, isNotNull);
    expect(copy!.path, endsWith('.pre-upgrade-vunknown'));

    // A second call must not overwrite the preserved bytes with
    // a later state of the store.
    await dbFile.writeAsString('later-bytes');
    final again = await AppDatabase.makePreUpgradeCopy(
      dbFile: dbFile,
      versionMarker: marker,
      currentVersion: 12,
    );
    expect(again!.path, copy.path);
    expect(await copy.readAsString(), 'original-bytes');
  });
}
