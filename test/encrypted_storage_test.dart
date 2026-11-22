import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show LazyDatabase;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';

/// Proof for the app's core privacy promise, at the file level:
///
/// 1. Symptom, meal, and medication entries written to the on-device
///    store survive a full close and reopen (an app restart).
/// 2. The stored file is ciphertext: it does not carry the plaintext
///    SQLite header, none of the entry text appears in the raw bytes,
///    and the entries cannot be read back without the key.
///
/// The database is opened exactly the way production opens it
/// (AppDatabase.openEncrypted): NativeDatabase with PRAGMA key and
/// cipher_memory_security in setup, and the same PRAGMA cipher_version
/// guard that makes production fail closed when SQLCipher is absent.
void main() {
  const testKey = 'zg-verify-test-key-not-a-real-secret';
  const symptomMarker = 'ZgVerifySymptomXq1';
  const mealMarker = 'ZgVerifyMealXq2';
  const medMarker = 'ZgVerifyMedXq3';

  late Directory dir;
  late File file;

  AppDatabase openWithKey(String key) {
    final escaped = key.replaceAll("'", "''");
    return AppDatabase(
      LazyDatabase(
        () async => NativeDatabase(
          file,
          setup: (rawDb) {
            rawDb
              ..execute("PRAGMA key = '$escaped';")
              ..execute('PRAGMA cipher_memory_security = ON;');
          },
        ),
      ),
    );
  }

  DateTime at(int hour) => DateTime(2026, 11, 7, hour).toUtc();

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('zg_encrypted_storage_');
    file = File(p.join(dir.path, 'zebra_guardian.db'));
  });

  tearDown(() async {
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  });

  test('entries persist across restart and the file at rest is ciphertext',
      () async {
    // First run: log one of each entry kind, then close (app shutdown).
    var db = openWithKey(testKey);
    final cipher = await db
        .customSelect('PRAGMA cipher_version;')
        .getSingleOrNull();
    expect(cipher?.data.values.first, isNotNull,
        reason: 'SQLCipher must be active in this build');
    final repo = LogRepository(db);
    await repo.logSymptom(
        symptom: symptomMarker, severity: 3, notes: 'verify', at: at(9));
    await repo.logMeal(
        mealType: 'Lunch',
        foods: const [mealMarker],
        glutenFree: true,
        ateOut: false,
        at: at(12));
    await repo.logMedication(name: medMarker, dose: '1 tablet', at: at(8));
    await db.close();

    // Inspect the stored bytes, not the in-app view.
    final bytes = await file.readAsBytes();
    expect(bytes.length, greaterThan(1024));
    final header = String.fromCharCodes(bytes.sublist(0, 16));
    expect(header.startsWith('SQLite format 3'), isFalse,
        reason: 'an encrypted store must not carry the plaintext header');
    final asText = latin1.decode(bytes, allowInvalid: true);
    for (final marker in [symptomMarker, mealMarker, medMarker]) {
      expect(asText.contains(marker), isFalse,
          reason: 'entry text must not appear in the stored file');
    }

    // Without the key, the entries cannot be read back.
    final noKey = AppDatabase(NativeDatabase(file));
    var readable = true;
    try {
      final rows = await LogRepository(noKey).symptoms();
      readable = rows.any((e) => e.symptom == symptomMarker);
    } catch (_) {
      readable = false;
    }
    await noKey.close();
    expect(readable, isFalse,
        reason: 'entries must be unreadable without the key');

    // Restart with the key: everything comes back intact.
    db = openWithKey(testKey);
    final repo2 = LogRepository(db);
    final symptoms = await repo2.symptoms();
    expect(symptoms, hasLength(1));
    expect(symptoms.single.symptom, symptomMarker);
    expect(symptoms.single.severity, 3);
    final meals = await repo2.meals();
    expect(meals, hasLength(1));
    expect(meals.single.foods, [mealMarker]);
    final meds = await repo2.medications();
    expect(meds, hasLength(1));
    expect(meds.single.name, medMarker);
    await db.close();
  });
}
