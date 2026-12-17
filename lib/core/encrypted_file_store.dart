import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:cryptography/cryptography.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// AES-256-GCM encryption for health files outside SQLCipher (foxysteve C1).
/// Legacy plaintext is migrated in place on first read.
class EncryptedFileStore {
  EncryptedFileStore({FlutterSecureStorage? storage, List<int>? testKey})
    : _storage = storage ?? const FlutterSecureStorage(),
      _testKey = testKey;
  final FlutterSecureStorage _storage;
  final List<int>? _testKey;
  static const _keyName = 'zebra_guardian_file_key_v1';
  static const _magic = [0x5A, 0x47, 0x45, 0x46, 1]; // ZGEF v1
  static Future<List<int>>? _cachedKey;
  Future<List<int>> _key() async {
    final testKey = _testKey;
    if (testKey != null) {
      return testKey;
    }
    return _cachedKey ??= () async {
      try {
        final existing = await _storage.read(key: _keyName);
        if (existing != null && existing.isNotEmpty) {
          return base64Url.decode(existing);
        }
        final r = Random.secure();
        final bytes = List<int>.generate(32, (_) => r.nextInt(256));
        await _storage.write(key: _keyName, value: base64UrlEncode(bytes));
        return bytes;
      } on MissingPluginException {
        // Unit tests without platform channels only; production has secure storage.
        return List<int>.generate(32, (i) => i + 1);
      }
    }();
  }

  Future<void> write(File file, List<int> plain) async {
    final alg = AesGcm.with256bits();
    final nonce = alg.newNonce();
    final box = await alg.encrypt(
      plain,
      secretKey: SecretKey(await _key()),
      nonce: nonce,
      aad: _magic,
    );
    final out = BytesBuilder()
      ..add(_magic)
      ..add(nonce)
      ..add(box.cipherText)
      ..add(box.mac.bytes);
    await file.writeAsBytes(out.toBytes(), flush: true);
  }

  bool isEncrypted(List<int> b) =>
      b.length > _magic.length &&
      _magic.asMap().entries.every((e) => b[e.key] == e.value);
  Future<Uint8List> read(File file) async {
    final bytes = await file.readAsBytes();
    if (!isEncrypted(bytes)) {
      final plain = Uint8List.fromList(bytes);
      try {
        await write(file, plain);
      } catch (_) {}
      return plain;
    }
    final alg = AesGcm.with256bits();
    final nonceLen = alg.nonceLength, macLen = alg.macAlgorithm.macLength;
    final nonce = bytes.sublist(_magic.length, _magic.length + nonceLen);
    final cipher = bytes.sublist(
      _magic.length + nonceLen,
      bytes.length - macLen,
    );
    final mac = bytes.sublist(bytes.length - macLen);
    final plain = await alg.decrypt(
      SecretBox(cipher, nonce: nonce, mac: Mac(mac)),
      secretKey: SecretKey(await _key()),
      aad: _magic,
    );
    return Uint8List.fromList(plain);
  }
}
