import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'db_key_store.dart';

part 'app_database.g.dart';

/// Symptom log rows. Row class: SymptomLog (kept distinct from the core
/// SymptomEntry model on purpose).
class SymptomLogs extends Table {
  TextColumn get id => text()();
  DateTimeColumn get timestamp => dateTime()();
  TextColumn get symptom => text()();
  IntColumn get severity => integer()();
  TextColumn get notes => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Meal log rows. Foods are stored as a JSON-encoded string list.
class MealLogs extends Table {
  TextColumn get id => text()();
  DateTimeColumn get timestamp => dateTime()();
  TextColumn get mealType => text()();
  TextColumn get foods => text()();
  BoolColumn get glutenFree =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get ateOut => boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Medication log rows.
class MedicationLogs extends Table {
  TextColumn get id => text()();
  DateTimeColumn get timestamp => dateTime()();
  TextColumn get name => text()();
  TextColumn get dose => text()();
  TextColumn get notes => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Zebra Guardian's local store: Drift over SQLCipher, following the
/// GG_PRO pattern (NativeDatabase + PRAGMA key in setup). Encrypted from
/// day one; the key lives in platform secure storage and never leaves
/// the device.
@DriftDatabase(tables: [SymptomLogs, MealLogs, MedicationLogs])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  /// Opens the on-device encrypted database, creating it on first run.
  ///
  /// Encryption is real only because pubspec.yaml selects the SQLCipher
  /// source for the sqlite3 native library (hooks.user_defines). This
  /// method verifies that at runtime: PRAGMA cipher_version returns a
  /// version string only when SQLCipher is actually compiled in, and a
  /// plaintext legacy file (from builds before the source selection)
  /// is removed rather than silently continued. Fails closed: if
  /// encryption is not active, the app refuses to open the store.
  static Future<AppDatabase> openEncrypted() async {
    final folder = await getApplicationDocumentsDirectory();
    final file = File(p.join(folder.path, 'zebra_guardian.db'));
    if (await file.exists() && await _isPlaintextSqlite(file)) {
      await file.delete();
    }
    final key = await DbKeyStore().getOrCreateKey();
    if (key.isEmpty) {
      throw StateError('Encryption key missing; refusing to open store.');
    }
    final escapedKey = key.replaceAll("'", "''");
    final db = AppDatabase(
      LazyDatabase(
        () async => NativeDatabase(
          file,
          setup: (rawDb) {
            rawDb
              ..execute("PRAGMA key = '$escapedKey';")
              ..execute('PRAGMA cipher_memory_security = ON;');
          },
        ),
      ),
    );
    final cipher = await db
        .customSelect('PRAGMA cipher_version;')
        .getSingleOrNull();
    if (cipher == null || cipher.data.values.first == null) {
      await db.close();
      throw StateError(
        'SQLCipher is not active in this build; refusing to open store.',
      );
    }
    return db;
  }

  /// A plaintext SQLite file starts with the ASCII header
  /// "SQLite format 3"; an SQLCipher file looks like random bytes.
  static Future<bool> _isPlaintextSqlite(File file) async {
    try {
      final raf = await file.open();
      final bytes = await raf.read(16);
      await raf.close();
      return String.fromCharCodes(bytes).startsWith('SQLite format 3');
    } catch (_) {
      return false;
    }
  }
}
