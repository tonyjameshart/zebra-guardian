import 'package:drift/drift.dart';

import '../models/document_record.dart';
import 'app_database.dart';

/// The imported-documents domain (schema v12): its own repository
/// file, per the god-file rule — LogRepository exposes it through
/// a lazy accessor, the way the episode layer is exposed. Rows are
/// DocumentRecordRows; the UI and the import flow see only
/// [DocumentRecord] models.
class DocumentRepository {
  DocumentRepository(this._db);

  final AppDatabase _db;

  /// Every saved document, newest import first.
  Future<List<DocumentRecord>> documents() async {
    final rows = await (_db.select(_db.documentRecordRows)
          ..orderBy([(t) => OrderingTerm.desc(t.importedAt)]))
        .get();
    return [for (final row in rows) _fromRow(row)];
  }

  /// The saved-documents stream (the import page's list).
  Stream<List<DocumentRecord>> watchDocuments() {
    return (_db.select(_db.documentRecordRows)
          ..orderBy([(t) => OrderingTerm.desc(t.importedAt)]))
        .watch()
        .map((rows) => [for (final row in rows) _fromRow(row)]);
  }

  Future<DocumentRecord?> documentById(String id) async {
    final row = await (_db.select(_db.documentRecordRows)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _fromRow(row);
  }

  /// Stores a reviewed-and-confirmed document record. This is the
  /// only write path: the import flow calls it after the user
  /// confirms on the review screen, never at parse time.
  Future<void> addDocument(DocumentRecord record) async {
    await _db.into(_db.documentRecordRows).insert(
          DocumentRecordRowsCompanion.insert(
            id: record.id,
            kind: record.kind,
            title: record.title,
            sourceName: record.sourceName,
            fileName: record.fileName,
            byteSize: record.byteSize,
            importedAt: record.importedAt,
            extractedText: Value(record.extractedText),
            documentDate: Value(record.documentDate),
            heartRateBpm: Value(record.heartRateBpm),
            rhythm: Value(record.rhythm),
            prIntervalMs: Value(record.prIntervalMs),
            qrsDurationMs: Value(record.qrsDurationMs),
            qtcIntervalMs: Value(record.qtcIntervalMs),
            axisDegrees: Value(record.axisDegrees),
            interpretation: Value(record.interpretation),
          ),
        );
  }

  /// Removes the record row. The stored file is the caller's to
  /// delete (DocumentStore), in whichever order suits it: a file
  /// without a row is invisible, a row without a file renders as
  /// "file missing" rather than breaking.
  Future<void> deleteDocument(String id) async {
    await (_db.delete(_db.documentRecordRows)
          ..where((t) => t.id.equals(id)))
        .go();
  }

  DocumentRecord _fromRow(DocumentRecordRow row) => DocumentRecord(
        id: row.id,
        kind: row.kind,
        title: row.title,
        sourceName: row.sourceName,
        fileName: row.fileName,
        byteSize: row.byteSize,
        importedAt: row.importedAt,
        extractedText: row.extractedText,
        documentDate: row.documentDate,
        heartRateBpm: row.heartRateBpm,
        rhythm: row.rhythm,
        prIntervalMs: row.prIntervalMs,
        qrsDurationMs: row.qrsDurationMs,
        qtcIntervalMs: row.qtcIntervalMs,
        axisDegrees: row.axisDegrees,
        interpretation: row.interpretation,
      );
}
