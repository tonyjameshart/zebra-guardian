import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/backup/backup_service.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/models/allergy_profile.dart';

void main() {
  const service = BackupService();

  Future<LogRepository> seededRepo(AppDatabase db) async {
    final repo = LogRepository(db);
    await repo.logSymptom(
      symptom: 'Bloating',
      severity: 4,
      at: DateTime(2026, 10, 30, 12),
    );
    await repo.logMeal(
      mealType: 'Lunch',
      foods: const ['rice bowl'],
      glutenFree: true,
      ateOut: false,
      at: DateTime(2026, 10, 30, 12, 5),
    );
    await repo.logMedication(
      name: 'Multivitamin',
      dose: '1 tablet',
      at: DateTime(2026, 10, 30, 8),
    );
    await repo.logVitals(
      position: 'Standing',
      heartRate: 104,
      systolic: 118,
      diastolic: 76,
      at: DateTime(2026, 10, 30, 9),
    );
    await repo.setTriggerWatched(
      name: 'Aged cheese',
      category: 'Foods',
      watched: true,
    );
    await repo.saveProfile(
      const AllergyProfile(
        packId: 'mcas',
        allergenKeys: {'gluten'},
        customAllergens: ['malt'],
      ),
    );
    await repo.addFavorite(
      kind: 'meal',
      label: 'Lunch: rice bowl',
      payload: const {'mealType': 'Lunch', 'foods': ['rice bowl']},
    );
    return repo;
  }

  test('round trip: export then import into a fresh store', () async {
    final db1 = AppDatabase(NativeDatabase.memory());
    final repo1 = await seededRepo(db1);
    final bytes = await service.exportBackup(repo1, 'correct horse');

    // Header: magic + version byte.
    expect(bytes.sublist(0, 4), [0x5A, 0x47, 0x42, 0x4B]);
    expect(bytes[4], BackupService.formatVersion);
    // The plaintext JSON must not be visible in the file.
    expect(String.fromCharCodes(bytes).contains('Bloating'), isFalse);

    final db2 = AppDatabase(NativeDatabase.memory());
    final repo2 = LogRepository(db2);
    await service.importBackup(repo2, bytes, 'correct horse');

    expect(await repo2.symptoms(), hasLength(1));
    expect((await repo2.symptoms()).single.symptom, 'Bloating');
    expect(await repo2.meals(), hasLength(1));
    expect(await repo2.medications(), hasLength(1));
    final vitals = await repo2.vitals();
    expect(vitals, hasLength(1));
    expect(vitals.single.summary, 'Standing: 104 bpm, 118/76');
    expect(
      (await repo2.watchedTriggers()).map((w) => w.name),
      ['Aged cheese'],
    );
    final profile = await repo2.profile();
    expect(profile.packId, 'mcas');
    expect(profile.customAllergens, ['malt']);
    expect(await repo2.favorites(), hasLength(1));

    await db1.close();
    await db2.close();
  });

  test('wrong password fails cleanly and changes nothing', () async {
    final db1 = AppDatabase(NativeDatabase.memory());
    final repo1 = await seededRepo(db1);
    final bytes = await service.exportBackup(repo1, 'right password');

    final db2 = AppDatabase(NativeDatabase.memory());
    final repo2 = LogRepository(db2);
    await repo2.logSymptom(
      symptom: 'Existing entry',
      severity: 2,
      at: DateTime(2026, 11, 1, 9),
    );

    await expectLater(
      service.importBackup(repo2, bytes, 'wrong password'),
      throwsA(isA<BackupException>()),
    );
    // The pre-existing data is untouched: no partial writes.
    final symptoms = await repo2.symptoms();
    expect(symptoms, hasLength(1));
    expect(symptoms.single.symptom, 'Existing entry');

    await db1.close();
    await db2.close();
  });

  test('tampered file fails authentication', () async {
    final db1 = AppDatabase(NativeDatabase.memory());
    final repo1 = await seededRepo(db1);
    final bytes = await service.exportBackup(repo1, 'pw');
    final tampered = Uint8List.fromList(bytes);
    // Flip a byte well inside the ciphertext.
    tampered[tampered.length - 20] ^= 0xFF;

    final db2 = AppDatabase(NativeDatabase.memory());
    final repo2 = LogRepository(db2);
    await expectLater(
      service.importBackup(repo2, tampered, 'pw'),
      throwsA(isA<BackupException>()),
    );
    expect(await repo2.symptoms(), isEmpty);

    await db1.close();
    await db2.close();
  });

  test('a random file is rejected as not a backup', () async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = LogRepository(db);
    await expectLater(
      service.importBackup(repo, Uint8List.fromList(List.filled(200, 7)), 'pw'),
      throwsA(isA<BackupException>()),
    );
    await db.close();
  });
}
