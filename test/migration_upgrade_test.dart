import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/test/test_flutter_secure_storage_platform.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/db_key_store.dart';

/// Real migration test (fresh-look audit, 2026-12-04): until now
/// every schema test built a fresh current-version database, so
/// the v1..v12 upgrade chain was verified only by reading it.
///
/// This builds a genuine v11 store on disk — every table and
/// index the current schema defines except the v12 documents
/// table, DDL taken from a live current database so it cannot
/// drift from the generated schema — stamps it user_version 11,
/// seeds a symptom row, then opens it and proves the upgrade ran:
/// user_version is the current version, the seeded row survived
/// untouched, and the new documents table works.
///
/// The first test opens the store the plain way; the second drives
/// the upgrade through the production entry point
/// (AppDatabase.openEncrypted), with the v11 file encrypted under
/// the faked keystore key, so the key fetch, the plaintext-file
/// guard, and the pre-upgrade safety copy run too.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;
  late File file;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('zg_migration_');
    file = File(p.join(dir.path, 'zebra_guardian.db'));
  });

  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  /// Builds the v11 store at [file] (see the file doc comment).
  /// When [encryptionKey] is given, the file is created encrypted
  /// with that key (PRAGMA key before any other write), so it can
  /// be opened through the production entry point.
  Future<void> buildV11Store(File file, {String? encryptionKey}) async {
    // Harvest the current schema's DDL from a live in-memory db.
    final probe = AppDatabase(NativeDatabase.memory());
    final ddlRows = await probe
        .customSelect(
          "SELECT name, sql FROM sqlite_master "
          "WHERE sql IS NOT NULL AND name NOT LIKE 'sqlite_%'",
        )
        .get();
    final infoRows = await probe
        .customSelect('PRAGMA table_info(symptom_logs)')
        .get();
    await probe.close();

    final ddl = <String>[
      for (final row in ddlRows)
        if (row.data['name'] != 'document_record_rows')
          row.data['sql'] as String,
    ];
    expect(ddl, isNotEmpty);

    final raw = sqlite3.open(file.path);
    try {
      if (encryptionKey != null) {
        raw.execute("PRAGMA key = '$encryptionKey'");
      }
      for (final statement in ddl) {
        raw.execute(statement);
      }
      // The harvested DDL is the current schema; a pre-v15
      // store has no correction columns (or scheduled_for), so
      // drop them to make the upgrade add them for real.
      for (final table in [
        'symptom_logs',
        'meal_logs',
        'medication_logs',
        'vital_logs',
        'pain_logs',
        'bristol_logs',
      ]) {
        raw.execute('ALTER TABLE $table DROP COLUMN corrections');
      }
      raw.execute('ALTER TABLE medication_logs DROP COLUMN scheduled_for');
      final columns = <String>[];
      final values = <Object?>[];
      for (final info in infoRows) {
        final name = info.data['name'] as String;
        // Dropped above: a pre-v15 store has no such column.
        if (name == 'corrections') continue;
        final type = (info.data['type'] as String? ?? '').toUpperCase();
        columns.add(name);
        values.add(switch (name) {
          'id' => 'mig-001',
          'timestamp' => 1762000000,
          'symptom' => 'MigraineMigMarker',
          'severity' => 4,
          _ => type.contains('INT')
              ? 0
              : type.contains('REAL') || type.contains('FLOA')
                  ? 0.0
                  : '',
        });
      }
      raw.execute(
        'INSERT INTO symptom_logs (${columns.join(', ')}) '
        'VALUES (${List.filled(columns.length, '?').join(', ')})',
        values,
      );
      raw.execute('PRAGMA user_version = 11');
    } finally {
      raw.close();
    }
  }

  test('v11 store upgrades to the current version with its data intact', () async {
    await buildV11Store(file);

    // Open through the app: the migration chain must run.
    final db = AppDatabase(NativeDatabase(file));
    try {
      final version = await db
          .customSelect('PRAGMA user_version')
          .getSingle();
      expect(version.data.values.first, 15);

      final symptoms = await db.select(db.symptomLogs).get();
      expect(symptoms, hasLength(1));
      expect(symptoms.single.symptom, 'MigraineMigMarker');
      expect(symptoms.single.severity, 4);

      // The v12 table exists and accepts rows.
      expect(await db.select(db.documentRecordRows).get(), isEmpty);
      await db.into(db.documentRecordRows).insert(
            DocumentRecordRowsCompanion.insert(
              id: 'doc-001',
              kind: 'report',
              title: 'Post-upgrade doc',
              sourceName: 'lab.pdf',
              fileName: 'lab.pdf',
              byteSize: 42,
              importedAt: DateTime(2026, 12, 4),
            ),
          );
      final docs = await db.select(db.documentRecordRows).get();
      expect(docs, hasLength(1));
      expect(docs.single.title, 'Post-upgrade doc');
    } finally {
      await db.close();
    }
  });

  /// Builds the v12 store at [file] (same harvest pattern as
  /// [buildV11Store], minus the v13 pain and Bristol tables and
  /// their timestamp indexes), stamps it user_version 12, and
  /// seeds a symptom row.
  Future<void> buildV12Store(File file) async {
    final probe = AppDatabase(NativeDatabase.memory());
    final ddlRows = await probe
        .customSelect(
          "SELECT name, sql FROM sqlite_master "
          "WHERE sql IS NOT NULL AND name NOT LIKE 'sqlite_%'",
        )
        .get();
    final infoRows = await probe
        .customSelect('PRAGMA table_info(symptom_logs)')
        .get();
    await probe.close();

    const excluded = {
      'pain_logs',
      'bristol_logs',
      'idx_pain_logs_timestamp',
      'idx_bristol_logs_timestamp',
    };
    final ddl = <String>[
      for (final row in ddlRows)
        if (!excluded.contains(row.data['name'])) row.data['sql'] as String,
    ];
    expect(ddl, isNotEmpty);

    final raw = sqlite3.open(file.path);
    try {
      for (final statement in ddl) {
        raw.execute(statement);
      }
      // The harvested DDL is the current schema; a pre-v15
      // store has no correction columns (or scheduled_for), so
      // drop them to make the upgrade add them for real.
      for (final table in [
        'symptom_logs',
        'meal_logs',
        'medication_logs',
        'vital_logs',
      ]) {
        raw.execute('ALTER TABLE $table DROP COLUMN corrections');
      }
      raw.execute('ALTER TABLE medication_logs DROP COLUMN scheduled_for');
      final columns = <String>[];
      final values = <Object?>[];
      for (final info in infoRows) {
        final name = info.data['name'] as String;
        // Dropped above: a pre-v15 store has no such column.
        if (name == 'corrections') continue;
        final type = (info.data['type'] as String? ?? '').toUpperCase();
        columns.add(name);
        values.add(switch (name) {
          'id' => 'mig-002',
          'timestamp' => 1762000000,
          'symptom' => 'MigraineMigMarker',
          'severity' => 4,
          _ => type.contains('INT')
              ? 0
              : type.contains('REAL') || type.contains('FLOA')
                  ? 0.0
                  : '',
        });
      }
      raw.execute(
        'INSERT INTO symptom_logs (${columns.join(', ')}) '
        'VALUES (${List.filled(columns.length, '?').join(', ')})',
        values,
      );
      raw.execute('PRAGMA user_version = 12');
    } finally {
      raw.close();
    }
  }

  test('v12 store upgrades to v15 with its data intact', () async {
    await buildV12Store(file);

    // Open through the app: the migration chain must run.
    final db = AppDatabase(NativeDatabase(file));
    try {
      final version = await db
          .customSelect('PRAGMA user_version')
          .getSingle();
      expect(version.data.values.first, 15);

      final symptoms = await db.select(db.symptomLogs).get();
      expect(symptoms, hasLength(1));
      expect(symptoms.single.symptom, 'MigraineMigMarker');
      expect(symptoms.single.severity, 4);

      // The v13 tables exist and accept rows.
      expect(await db.select(db.painLogs).get(), isEmpty);
      await db.into(db.painLogs).insert(
            PainLogsCompanion.insert(
              id: 'pain-001',
              timestamp: DateTime(2026, 12, 6, 9, 0),
              level: 7,
            ),
          );
      final pains = await db.select(db.painLogs).get();
      expect(pains, hasLength(1));
      expect(pains.single.level, 7);

      expect(await db.select(db.bristolLogs).get(), isEmpty);
      await db.into(db.bristolLogs).insert(
            BristolLogsCompanion.insert(
              id: 'bris-001',
              timestamp: DateTime(2026, 12, 6, 9, 5),
              type: 4,
              color: const Value('classic_brown'),
            ),
          );
      final bristols = await db.select(db.bristolLogs).get();
      expect(bristols, hasLength(1));
      expect(bristols.single.type, 4);
      expect(bristols.single.color, 'classic_brown');
    } finally {
      await db.close();
    }
  });

  test('v11 store upgrades to the current version through AppDatabase.openEncrypted()',
      () async {
    const testKey = 'zg-migration-test-key';
    // The production open path reads the key from the platform
    // keystore and the store from the documents directory; both
    // are faked here (in-memory keystore holding the key the v11
    // file is encrypted with, this test's temp dir).
    final secure = <String, String>{DbKeyStore.storageKey: testKey};
    final previous = FlutterSecureStoragePlatform.instance;
    FlutterSecureStoragePlatform.instance =
        TestFlutterSecureStoragePlatform(secure);
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'getApplicationDocumentsDirectory') {
        return dir.path;
      }
      return null;
    });
    try {
      await buildV11Store(file, encryptionKey: testKey);
      // The v11 file on disk is ciphertext, not a plaintext
      // database: a plaintext file would be deleted, not migrated,
      // by the production open.
      final header = String.fromCharCodes(
        (await file.readAsBytes()).sublist(0, 16),
      );
      expect(header.startsWith('SQLite format 3'), isFalse);

      final db = await AppDatabase.openEncrypted();
      try {
        final version = await db
            .customSelect('PRAGMA user_version')
            .getSingle();
        expect(version.data.values.first, 15);

        final symptoms = await db.select(db.symptomLogs).get();
        expect(symptoms, hasLength(1));
        expect(symptoms.single.symptom, 'MigraineMigMarker');
        expect(symptoms.single.severity, 4);

        // The v12 table exists and accepts rows.
        expect(await db.select(db.documentRecordRows).get(), isEmpty);
      } finally {
        await db.close();
      }

      // The pre-upgrade safety copy was kept aside. No version
      // marker existed, so it is named for the unknown version.
      expect(
        File(p.join(dir.path, 'zebra_guardian.db.pre-upgrade-vunknown'))
            .existsSync(),
        isTrue,
      );
    } finally {
      FlutterSecureStoragePlatform.instance = previous;
      messenger.setMockMethodCallHandler(channel, null);
    }
  });
}
