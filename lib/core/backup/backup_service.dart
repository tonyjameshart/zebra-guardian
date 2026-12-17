import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';

import '../database/log_repository.dart';
import '../documents/document_store.dart';
import '../models/document_record.dart';
import '../models/stored_photo.dart';
import '../photos/photo_store.dart';

/// A backup failure the UI can show plainly: wrong password, damaged
/// file, or a file that is not a Zebra Guardian backup at all.
class BackupException implements Exception {
  const BackupException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// A decrypted, validated backup, opened for inspection before any
/// restore decision (v17). The restore screen uses this to warn
/// about photo volume before replacing the store; the restore itself
/// then runs from the same decoded payload, so what was inspected is
/// exactly what gets restored.
class BackupInspection {
  const BackupInspection({
    required this.exportedAt,
    required this.data,
    required this.photoBytes,
    required this.photoCount,
    required this.photoTotalBytes,
    this.documentBytes = const {},
  });

  final DateTime? exportedAt;

  /// The store dump (repository JSON shapes).
  final Map<String, dynamic> data;

  /// Photo id to base64 image bytes, for the photos whose bytes were
  /// embedded in the backup. Empty for backups made before v17.
  final Map<String, String> photoBytes;

  final int photoCount;
  final int photoTotalBytes;

  /// Document id to base64 PDF bytes, for the imported documents
  /// whose files were embedded in the backup (schema v12). Empty
  /// for backups made before documents existed.
  final Map<String, String> documentBytes;
}

/// Password-protected backup and restore for device transfers.
///
/// File layout: a small plain header (magic "ZGBK", format version,
/// salt, nonce) followed by AES-GCM ciphertext. The key comes from the
/// user's password via PBKDF2-HMAC-SHA256 (120,000 iterations). The
/// password is never logged, stored, or written anywhere; it lives
/// only in memory for the duration of one export or import.
///
/// Import decrypts and validates the whole file BEFORE the store is
/// touched, and the restore itself runs in a single transaction, so a
/// wrong password or a damaged file can never leave a half-restored
/// store behind.
class BackupService {
  const BackupService();

  static const int formatVersion = 1;
  static const int _pbkdf2Iterations = 120000;
  static const int _saltLength = 16;
  static const List<int> _magic = [0x5A, 0x47, 0x42, 0x4B]; // "ZGBK"

  Future<SecretKey> _deriveKey(String password, List<int> salt) {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: _pbkdf2Iterations,
      bits: 256,
    );
    return pbkdf2.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );
  }

  Future<Uint8List> exportBackup(
    LogRepository repository,
    String password, {
    PhotoStore? photoStore,
    DocumentStore? documentStore,
  }) async {
    if (password.isEmpty) {
      throw const BackupException('Choose a password for the backup.');
    }
    final data = await repository.dumpAllData();
    // Photo bytes ride inside the encrypted payload next to the
    // metadata (v17): a backup that lost the pictures would quietly
    // break every photo reference in it. The format version stays 1:
    // older builds ignore the extra key, newer ones restore the
    // files from it.
    final photoBytes = <String, String>{};
    if (photoStore != null) {
      for (final raw in (data['photos'] as List?) ?? const []) {
        final meta = StoredPhoto.fromJson((raw as Map).cast<String, dynamic>());
        final bytes = await photoStore.bytesFor(meta.id);
        if (bytes != null) {
          photoBytes[meta.id] = await compute(base64Encode, bytes);
        }
      }
    }
    // Imported documents ride the same way (v12): the record
    // without its PDF would be a title pointing at nothing.
    final documentBytes = <String, String>{};
    if (documentStore != null) {
      for (final raw in (data['documents'] as List?) ?? const []) {
        final doc = DocumentRecord.fromJson(
          (raw as Map).cast<String, dynamic>(),
        );
        final bytes = await documentStore.bytesFor(doc.fileName);
        if (bytes != null) {
          documentBytes[doc.id] = await compute(base64Encode, bytes);
        }
      }
    }
    final payload = <String, dynamic>{
      'format': 'zebra-guardian-backup',
      'version': formatVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'data': data,
      if (photoBytes.isNotEmpty) 'photoBytes': photoBytes,
      if (documentBytes.isNotEmpty) 'documentBytes': documentBytes,
    };
    final plain = await compute(
      (Map<String, dynamic> p) => utf8.encode(jsonEncode(p)),
      payload,
    );

    final random = Random.secure();
    final salt = List<int>.generate(_saltLength, (_) => random.nextInt(256));
    final algorithm = AesGcm.with256bits();
    final nonce = algorithm.newNonce();
    final key = await _deriveKey(password, salt);
    final box = await algorithm.encrypt(
      plain,
      secretKey: key,
      nonce: nonce,
      aad: [..._magic, formatVersion],
    );

    final out = BytesBuilder()
      ..add(_magic)
      ..add([formatVersion])
      ..add(salt)
      ..add(nonce)
      ..add(box.cipherText)
      ..add(box.mac.bytes);
    return out.toBytes();
  }

  /// Decrypts and validates [bytes] WITHOUT touching the store, so
  /// the caller can show what the backup holds (notably its photo
  /// volume) and confirm before [restoreInspected] runs.
  Future<BackupInspection> inspectBackup(
    Uint8List bytes,
    String password,
  ) async {
    final payload = await _decrypt(bytes, password);
    final data = (payload['data'] as Map).cast<String, dynamic>();
    final photos = [
      for (final raw in (data['photos'] as List?) ?? const [])
        StoredPhoto.fromJson((raw as Map).cast<String, dynamic>()),
    ];
    final photoBytes = <String, String>{
      for (final e in ((payload['photoBytes'] as Map?) ?? const {}).entries)
        e.key as String: e.value as String,
    };
    final documentBytes = <String, String>{
      for (final e in ((payload['documentBytes'] as Map?) ?? const {}).entries)
        e.key as String: e.value as String,
    };
    return BackupInspection(
      exportedAt: DateTime.tryParse(payload['exportedAt'] as String? ?? ''),
      data: data,
      photoBytes: photoBytes,
      photoCount: photos.length,
      photoTotalBytes: photos.fold<int>(0, (sum, p) => sum + p.byteSize),
      documentBytes: documentBytes,
    );
  }

  /// Restores a previously inspected backup: the store replace runs
  /// in one transaction, then the embedded photo files are written
  /// back (each write is best-effort; a photo that fails leaves a
  /// reference readers treat as "no photo", never a broken record).
  Future<void> restoreInspected(
    LogRepository repository,
    BackupInspection inspection, {
    PhotoStore? photoStore,
    DocumentStore? documentStore,
  }) async {
    await repository.restoreAllData(inspection.data);
    if (photoStore != null && inspection.photoBytes.isNotEmpty) {
      for (final raw in (inspection.data['photos'] as List?) ?? const []) {
        final meta = StoredPhoto.fromJson((raw as Map).cast<String, dynamic>());
        final encoded = inspection.photoBytes[meta.id];
        if (encoded == null) continue;
        try {
          await photoStore.restoreFile(
            meta,
            await compute(base64Decode, encoded),
          );
        } catch (_) {
          // Damaged photo bytes never block the record restore.
        }
      }
    }
    if (documentStore != null && inspection.documentBytes.isNotEmpty) {
      for (final raw in (inspection.data['documents'] as List?) ?? const []) {
        final doc = DocumentRecord.fromJson(
          (raw as Map).cast<String, dynamic>(),
        );
        final encoded = inspection.documentBytes[doc.id];
        if (encoded == null) continue;
        try {
          await documentStore.restoreFile(
            doc.fileName,
            await compute(base64Decode, encoded),
          );
        } catch (_) {
          // Damaged document bytes never block the record restore.
        }
      }
    }
  }

  Future<void> importBackup(
    LogRepository repository,
    Uint8List bytes,
    String password, {
    PhotoStore? photoStore,
    DocumentStore? documentStore,
  }) async {
    final inspection = await inspectBackup(bytes, password);
    await restoreInspected(
      repository,
      inspection,
      photoStore: photoStore,
      documentStore: documentStore,
    );
  }

  /// The decrypt-and-validate half of import, unchanged since format
  /// version 1: header checks, AEAD verification, payload shape.
  Future<Map<String, dynamic>> _decrypt(
    Uint8List bytes,
    String password,
  ) async {
    final nonceLength = AesGcm.with256bits().nonceLength;
    final macLength = AesGcm.with256bits().macAlgorithm.macLength;
    final headerLength = _magic.length + 1 + _saltLength + nonceLength;
    if (bytes.length < headerLength + macLength) {
      throw const BackupException('That file is not a Zebra Guardian backup.');
    }
    for (var i = 0; i < _magic.length; i++) {
      if (bytes[i] != _magic[i]) {
        throw const BackupException(
          'That file is not a Zebra Guardian backup.',
        );
      }
    }
    final version = bytes[_magic.length];
    if (version != formatVersion) {
      throw BackupException(
        'This backup uses format version $version, which this version of '
        'the app cannot read.',
      );
    }
    final salt = bytes.sublist(_magic.length + 1, headerLength - nonceLength);
    final nonce = bytes.sublist(headerLength - nonceLength, headerLength);
    final cipherText = bytes.sublist(headerLength, bytes.length - macLength);
    final mac = bytes.sublist(bytes.length - macLength);

    final key = await _deriveKey(password, salt);
    final algorithm = AesGcm.with256bits();
    List<int> plain;
    try {
      plain = await algorithm.decrypt(
        SecretBox(cipherText, nonce: nonce, mac: Mac(mac)),
        secretKey: key,
        aad: [..._magic, formatVersion],
      );
    } on SecretBoxAuthenticationError {
      throw const BackupException(
        'Wrong password, or the backup file is damaged.',
      );
    }

    Map<String, dynamic> payload;
    try {
      payload = await compute(
        (List<int> b) =>
            (jsonDecode(utf8.decode(b)) as Map).cast<String, dynamic>(),
        plain,
      );
    } catch (_) {
      throw const BackupException('The backup file is damaged.');
    }
    if (payload['format'] != 'zebra-guardian-backup' ||
        payload['data'] is! Map) {
      throw const BackupException('The backup file is damaged.');
    }
    return payload;
  }
}
