import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Holds the SQLCipher key for the local store. The key is generated on
/// first run (256 bits, from a secure random source) and kept in the
/// platform keystore via flutter_secure_storage. It is never written to
/// the database file, never logged, and never leaves the device.
class DbKeyStore {
  DbKeyStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  static const String storageKey = 'zebra_guardian_db_key_v1';

  final FlutterSecureStorage _storage;

  Future<String> getOrCreateKey() async {
    final existing = await _storage.read(key: storageKey);
    if (existing != null && existing.isNotEmpty) return existing;
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    final key = base64UrlEncode(bytes);
    await _storage.write(key: storageKey, value: key);
    return key;
  }
}
