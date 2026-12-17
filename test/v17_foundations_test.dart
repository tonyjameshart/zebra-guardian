import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image/image.dart' as img;
import 'package:zebra_guardian/core/backup/backup_service.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/models/allergy_profile.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/core/models/product.dart';
import 'package:zebra_guardian/core/patterns/digest.dart';
import 'package:zebra_guardian/core/patterns/pattern_detector.dart';
import 'package:zebra_guardian/core/photos/photo_store.dart';
import 'package:zebra_guardian/features/log/vitals_photo.dart';
import 'package:zebra_guardian/features/scan/open_food_facts.dart';
import 'package:zebra_guardian/features/scan/verdict_engine.dart';
import 'package:zebra_guardian/features/scan/verdict_provenance.dart';
import 'package:zebra_guardian/l10n/app_language.dart';

/// v17 foundations and shown-work: photo storage (schema v9), the
/// privacy ledger, the finished cache, the weekly digest, the cuff
/// parser, verdict provenance, and finding confidence. All fixtures
/// synthetic.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Uint8List bigPng() {
    final image = img.Image(width: 2400, height: 1200);
    img.fill(image, color: img.ColorRgb8(200, 60, 60));
    return img.encodePng(image);
  }

  group('photo store', () {
    test('downscales on save, caches a thumbnail, deletes cleanly',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = LogRepository(db);
      addTearDown(db.close);
      final dir = await Directory.systemTemp.createTemp('zg-photos-');
      addTearDown(() => dir.delete(recursive: true));
      final store = PhotoStore(repo, photosDir: () async => dir);

      final photo = await store.savePhoto(bigPng());
      expect(photo, isNotNull);
      final file = await store.fileFor(photo!.id);
      expect(file, isNotNull);
      expect((await file!.readAsBytes()).sublist(0,4), [0x5A,0x47,0x45,0x46]); // ZGEF encrypted at rest (C1)
      final stored = img.decodeImage((await store.bytesFor(photo.id))!);
      expect(stored!.width, PhotoStore.maxLongEdge);
      expect(await store.fileFor(photo.id, thumbnail: true), isNotNull);
      expect(await repo.photoRows(), hasLength(1));
      expect(await store.totalBytes(), photo.byteSize);

      await store.deletePhoto(photo.id);
      expect(await repo.photoRows(), isEmpty);
      expect(await store.fileFor(photo.id), isNull);
    });

    test('photo ids round-trip through entries, dump, and restore',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = LogRepository(db);
      addTearDown(db.close);
      await repo.logMeal(
        mealType: 'Lunch',
        foods: const ['rice'],
        glutenFree: true,
        ateOut: false,
        photoId: 'ph-test-1',
      );
      await repo.addMedicationSchedule(
        name: 'Samplezole',
        dose: '5 mg',
        times: const ['08:00'],
        photoId: 'ph-test-2',
      );
      expect((await repo.meals()).single.photoId, 'ph-test-1');
      expect(
        (await repo.medicationSchedules()).single.photoId,
        'ph-test-2',
      );

      final db2 = AppDatabase(NativeDatabase.memory());
      final repo2 = LogRepository(db2);
      addTearDown(db2.close);
      await repo2.restoreAllData(await repo.dumpAllData());
      expect((await repo2.meals()).single.photoId, 'ph-test-1');
      expect(
        (await repo2.medicationSchedules()).single.photoId,
        'ph-test-2',
      );
    });

    test('backup carries photo bytes and restore writes them back',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = LogRepository(db);
      addTearDown(db.close);
      final dir1 = await Directory.systemTemp.createTemp('zg-bk1-');
      final dir2 = await Directory.systemTemp.createTemp('zg-bk2-');
      addTearDown(() => dir1.delete(recursive: true));
      addTearDown(() => dir2.delete(recursive: true));
      final store1 = PhotoStore(repo, photosDir: () async => dir1);
      final photo = await store1.savePhoto(bigPng());
      expect(photo, isNotNull);

      const service = BackupService();
      final bytes = await service.exportBackup(
        repo,
        'pw',
        photoStore: store1,
      );
      final inspection = await service.inspectBackup(bytes, 'pw');
      expect(inspection.photoCount, 1);
      expect(inspection.photoTotalBytes, photo!.byteSize);

      final db2 = AppDatabase(NativeDatabase.memory());
      final repo2 = LogRepository(db2);
      addTearDown(db2.close);
      final store2 = PhotoStore(repo2, photosDir: () async => dir2);
      await service.importBackup(repo2, bytes, 'pw', photoStore: store2);
      expect(await repo2.photoRows(), hasLength(1));
      final restored = await store2.bytesFor(photo.id);
      expect(restored, isNotNull);
      expect(restored!.length, photo.byteSize);
    });
  });

  group('privacy ledger and cache refresh', () {
    test('every lookup outcome is recorded', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = LogRepository(db);
      addTearDown(db.close);

      final okClient = MockClient((request) async {
        return http.Response(
          '{"status": 1, "product": {"product_name": "Rice Crackers", '
          '"allergens_tags": []}}',
          200,
        );
      });
      final ok = ProductLookupService(repo, client: okClient);
      expect(await ok.lookup('1234567890123'), isNotNull);

      final missClient = MockClient((request) async {
        return http.Response('{"status": 0}', 404);
      });
      final miss = ProductLookupService(repo, client: missClient);
      expect(await miss.lookup('2234567890123'), isNull);

      final errClient = MockClient((request) async {
        throw http.ClientException('no route');
      });
      final err = ProductLookupService(repo, client: errClient);
      await expectLater(err.lookup('3234567890123'), throwsA(anything));

      final calls = await repo.networkCalls();
      expect(calls.map((c) => c.outcome).toSet(),
          {'ok', 'not_found', 'error'});
      expect(calls.every((c) => c.endpointClass == 'barcode_lookup'),
          isTrue);
      final okRow = calls.singleWhere((c) => c.outcome == 'ok');
      expect(okRow.responseBytes, greaterThan(0));
    });

    test('refresh bypasses the cache and updates it', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = LogRepository(db);
      addTearDown(db.close);
      var body =
          '{"status": 1, "product": {"product_name": "Old Name", '
          '"allergens_tags": []}}';
      final client = MockClient((request) async => http.Response(body, 200));
      final service = ProductLookupService(repo, client: client);

      expect((await service.lookup('1234567890123'))!.name, 'Old Name');
      body = '{"status": 1, "product": {"product_name": "New Name", '
          '"allergens_tags": ["en:gluten"]}}';
      // The cache still answers first...
      expect((await service.lookup('1234567890123'))!.name, 'Old Name');
      // ...until a refresh goes back to the source.
      final fresh = await service.refresh('1234567890123');
      expect(fresh!.name, 'New Name');
      expect(fresh.label.allergenKeys, {'gluten'});
      expect((await service.lookup('1234567890123'))!.name, 'New Name');
    });
  });

  group('weekly digest', () {
    test('counts the last 7 days and surfaces the top finding', () {
      final now = DateTime(2026, 11, 4, 12);
      SymptomEntry symptom(int daysAgo, int severity) => SymptomEntry(
            id: 's$daysAgo-$severity',
            timestamp: now.subtract(Duration(days: daysAgo)),
            symptom: 'Pain',
            severity: severity,
          );
      MealEntry meal(int daysAgo) => MealEntry(
            id: 'm$daysAgo',
            timestamp: now.subtract(Duration(days: daysAgo)),
            mealType: 'Lunch',
            foods: const ['rice'],
            glutenFree: true,
            ateOut: false,
          );
      const finding = PatternFinding(
        factor: 'Restaurant meals',
        hits: 4,
        episodes: 6,
      );
      final digest = buildWeeklyDigest(
        symptoms: [symptom(0, 2), symptom(1, 4), symptom(9, 5)],
        meals: [meal(0), meal(3), meal(8)],
        findings: const [finding],
        now: now,
      );
      expect(digest.symptomCount, 2);
      expect(digest.flareCount, 1);
      expect(digest.mealCount, 2);
      expect(digest.topFinding, finding);

      final empty = buildWeeklyDigest(
        symptoms: const [],
        meals: const [],
        findings: const [],
        now: now,
      );
      expect(empty.topFinding, isNull);
      expect(empty.symptomCount, 0);
    });
  });

  group('cuff photo parsing', () {
    test('labeled values anchor the reading', () {
      final reading = parseCuffReading(['SYS 128', 'DIA 84', 'PULSE 72']);
      expect(reading.systolic, 128);
      expect(reading.diastolic, 84);
      expect(reading.heartRate, 72);
      expect(reading.weak, isFalse);
    });

    test('unlabeled values fall back to plausible ordering', () {
      final reading = parseCuffReading(['128', '84', '72']);
      expect(reading.systolic, 128);
      expect(reading.diastolic, 84);
      expect(reading.heartRate, 72);
      expect(reading.weak, isFalse);
    });

    test('no plausible values is a weak, empty parse', () {
      final reading = parseCuffReading(['hello', 'world']);
      expect(reading.isEmpty, isTrue);
      expect(reading.weak, isTrue);
    });
  });

  group('verdict provenance', () {
    final profile = AllergyProfile.defaults();

    List<ProvenanceFactKind> kinds(LabelData label) {
      final verdict = const VerdictEngine().evaluate(label, profile);
      return buildProvenanceFacts(
        verdict: verdict,
        label: label,
        profile: profile,
        fetchedAt: DateTime(2026, 11, 4),
        now: DateTime(2026, 11, 4, 1),
      ).map((f) => f.kind).toList();
    }

    test('a declared-allergen match is a list fact', () {
      final found = kinds(
        const LabelData(
          ingredientsText: 'rice flour',
          allergenKeys: {'gluten'},
          traceKeys: {},
          hasAllergenData: true,
        ),
      );
      expect(found.first, ProvenanceFactKind.matchedAllergenList);
      expect(found, contains(ProvenanceFactKind.certificationUnknown));
      expect(found, contains(ProvenanceFactKind.dataAge));
    });

    test('traces and gaps are their own facts', () {
      final found = kinds(
        const LabelData(
          ingredientsText: '',
          allergenKeys: {},
          traceKeys: {'wheat'},
          hasAllergenData: false,
        ),
      );
      expect(found, contains(ProvenanceFactKind.traceCaution));
      expect(found, contains(ProvenanceFactKind.noIngredients));
      expect(found, contains(ProvenanceFactKind.noDeclaration));
    });

    test('a clean verdict shows what was checked and not found', () {
      final found = kinds(
        const LabelData(
          ingredientsText: 'rice flour, salt',
          allergenKeys: {},
          traceKeys: {},
          hasAllergenData: true,
        ),
      );
      expect(
        found.where((k) => k == ProvenanceFactKind.checkedNotFound),
        hasLength(2), // gluten and wheat, the default profile's pair
      );
    });
  });

  group('finding confidence bands', () {
    test('bands follow the fixed rule', () {
      expect(
        const PatternFinding(factor: 'x', hits: 5, episodes: 10).confidence,
        FindingConfidence.strong,
      );
      expect(
        const PatternFinding(factor: 'x', hits: 4, episodes: 10).confidence,
        FindingConfidence.moderate,
      );
      expect(
        const PatternFinding(factor: 'x', hits: 3, episodes: 10).confidence,
        FindingConfidence.early,
      );
      expect(
        const PatternFinding(factor: 'x', hits: 3, episodes: 3).confidence,
        FindingConfidence.early,
      );
    });
  });

  group('v17 strings exist in both languages', () {
    test('spot checks', () {
      expect(AppStrings.en.whyThisVerdict, 'Why this verdict');
      expect(AppStrings.es.whyThisVerdict, 'Por qué este veredicto');
      expect(AppStrings.en.badgeBottle, 'Pill bottle');
      expect(AppStrings.es.badgeBottle, 'Frasco');
      expect(AppStrings.en.privacyTitle, 'Network activity');
      expect(AppStrings.es.privacyTitle, 'Actividad de red');
      expect(AppStrings.en.digestTitle, isNot(AppStrings.es.digestTitle));
      expect(AppStrings.en.importTitle, 'Import records');
      expect(AppStrings.es.importTitle, 'Importar registros');
      expect(AppStrings.en.findingEvidenceCounts(4, 6, 67),
          contains('4 of 6'));
      expect(AppStrings.es.findingEvidenceCounts(4, 6, 67),
          contains('4 de 6'));
    });
  });
}
