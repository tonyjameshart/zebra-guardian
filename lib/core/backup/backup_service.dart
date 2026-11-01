import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../database/log_repository.dart';

/// A backup failure the UI can show plainly: wrong password, damaged
/// file, or a file that is not a Zebra Guardian backup at all.
class BackupException implements Exception {
  const BackupException(this.message);

  final String message;

  @override
  String toString() => message;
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
    String password,
  ) async {
    if (password.isEmpty) {
      throw const BackupException('Choose a password for the backup.');
    }
    final payload = <String, dynamic>{
      'format': 'zebra-guardian-backup',
      'version': formatVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'data': await repository.dumpAllData(),
    };
    final plain = utf8.encode(jsonEncode(payload));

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

  Future<void> importBackup(
    LogRepository repository,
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
      payload = (jsonDecode(utf8.decode(plain)) as Map)
          .cast<String, dynamic>();
    } catch (_) {
      throw const BackupException('The backup file is damaged.');
    }
    if (payload['format'] != 'zebra-guardian-backup' ||
        payload['data'] is! Map) {
      throw const BackupException('The backup file is damaged.');
    }

    // Decryption and validation are complete; only now touch the store.
    await repository.restoreAllData(
      (payload['data'] as Map).cast<String, dynamic>(),
    );
  }
}
