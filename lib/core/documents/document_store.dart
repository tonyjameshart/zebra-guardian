import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../encrypted_file_store.dart';

/// Where imported document files live: `<app documents>/documents/`,
/// the original PDF bytes stored exactly as picked — no
/// re-encoding, no downscaling (a report is evidence; the photo
/// store's JPEG pipeline would destroy it). The encrypted store
/// holds only the DocumentRecord metadata; files are referenced by
/// name, the PhotoStore pattern.
///
/// Best-effort by contract, like PhotoStore: platform failures
/// return null / do nothing rather than throwing into a flow. The
/// one exception is the import save itself, which treats a failed
/// file write as a failed import — a document record whose file
/// was never stored would be a false record, so the review screen
/// checks [savePdf]'s result before writing the record.
///
/// The root-directory provider is injectable so tests can point
/// the store at a temp directory.
class DocumentStore {
  DocumentStore({
    Future<Directory> Function()? documentsDir,
    EncryptedFileStore? encryptedStore,
  }) : _documentsDir = documentsDir ?? _defaultDocumentsDir,
       _encrypted = encryptedStore ?? EncryptedFileStore();

  final Future<Directory> Function() _documentsDir;
  final EncryptedFileStore _encrypted;

  static Future<Directory> _defaultDocumentsDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'documents'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  /// The file name a document id is stored under.
  static String fileNameFor(String documentId) => '$documentId.pdf';

  /// Writes [bytes] as the stored file for [documentId], returning
  /// the file, or null when the write failed.
  Future<File?> savePdf(String documentId, Uint8List bytes) async {
    try {
      final dir = await _documentsDir();
      if (!await dir.exists()) await dir.create(recursive: true);
      final file = File(p.join(dir.path, fileNameFor(documentId)));
      await _encrypted.write(file, bytes);
      return file;
    } catch (_) {
      return null;
    }
  }

  /// The stored file for [fileName], or null when it is gone (an
  /// old backup can restore the record without the bytes; readers
  /// render "file missing" then).
  Future<File?> fileFor(String fileName) async {
    try {
      final dir = await _documentsDir();
      final file = File(p.join(dir.path, fileName));
      return await file.exists() ? file : null;
    } catch (_) {
      return null;
    }
  }

  Future<Uint8List?> bytesFor(String fileName) async {
    final file = await fileFor(fileName);
    if (file == null) return null;
    try {
      return await _encrypted.read(file);
    } catch (_) {
      return null;
    }
  }

  /// Writes [bytes] back as the file for an existing (restored)
  /// metadata record. Used by backup restore; the bytes are
  /// stored as given (they are the original PDF, untouched).
  Future<void> restoreFile(String fileName, Uint8List bytes) async {
    try {
      final dir = await _documentsDir();
      if (!await dir.exists()) await dir.create(recursive: true);
      await _encrypted.write(File(p.join(dir.path, fileName)), bytes);
    } catch (_) {
      // A file that fails to restore leaves a dangling reference,
      // which readers treat as "file missing". The record stands.
    }
  }

  /// Deletes the stored file. A missing file is fine.
  Future<void> deleteFile(String fileName) async {
    try {
      final dir = await _documentsDir();
      final file = File(p.join(dir.path, fileName));
      if (await file.exists()) await file.delete();
    } catch (_) {
      // Best-effort: the record delete is what the user sees.
    }
  }
}
