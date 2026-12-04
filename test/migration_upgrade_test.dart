import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:zebra_guardian/core/database/app_database.dart';

/// Real migration test (fresh-look audit, 2026-12-04): until now
/// every schema test built a fresh current-version database, so
/// the v1..v12 upgrade chain was verified only by reading it.
///
/// This builds a genuine v11 store on disk — every table and
/// index the current schema defines except the v12 documents
/// table, DDL taken from a live current database so it cannot
/// drift from the generated schema — stamps it user_version 11,
/// seeds a symptom row, then opens it through AppDatabase and
/// proves the upgrade ran: user_version is 12, the seeded row
/// survived untouched, and the new documents table works.
void main() {
  late Directory dir;
  late File file;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('zg_migration_');
    file = File(p.join(dir.path, 'zebra_guardian.db'));
  });

  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  test('v11 store upgrades to v12 with its data intact', () async {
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

    // Build the v11 file with raw sqlite3.
    final raw = sqlite3.open(file.path);
    try {
      for (final statement in ddl) {
        raw.execute(statement);
      }
      final columns = <String>[];
      final values = <Object?>[];
      for (final info in infoRows) {
        final name = info.data['name'] as String;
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

    // Open through the app: the migration chain must run.
    final db = AppDatabase(NativeDatabase(file));
    try {
      final version = await db
          .customSelect('PRAGMA user_version')
          .getSingle();
      expect(version.data.values.first, 12);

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
}
