import 'dart:convert';

import 'package:flutter_secure_storage/test/test_flutter_secure_storage_platform.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/db_key_store.dart';

/// DbKeyStore (code-review H2): the 256-bit SQLCipher key is
/// generated once, persisted in the platform keystore, and read
/// back identically — including by a fresh DbKeyStore instance,
/// which proves the key lives in storage, not in memory. The
/// platform keystore is the plugin's own in-memory test fake.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Map<String, String> store;
  late FlutterSecureStoragePlatform previous;

  setUp(() {
    store = <String, String>{};
    previous = FlutterSecureStoragePlatform.instance;
    FlutterSecureStoragePlatform.instance =
        TestFlutterSecureStoragePlatform(store);
  });

  tearDown(() {
    FlutterSecureStoragePlatform.instance = previous;
  });

  test('first call generates a 256-bit key and stores it', () async {
    final key = await DbKeyStore().getOrCreateKey();
    expect(key, isNotEmpty);
    // 32 random bytes, base64url-encoded (44 chars with padding).
    expect(key.length, 44);
    expect(base64Url.decode(key), hasLength(32));
    // The stored value is the key that was returned.
    expect(store[DbKeyStore.storageKey], key);
  });

  test('second call returns the identical key', () async {
    final first = await DbKeyStore().getOrCreateKey();
    final second = await DbKeyStore().getOrCreateKey();
    expect(second, first);
  });

  test('a stored key survives a new DbKeyStore instance', () async {
    final first = await DbKeyStore().getOrCreateKey();
    final again = await DbKeyStore().getOrCreateKey();
    expect(again, first);
    // Nothing was written twice: the second instance read, not
    // regenerated.
    expect(store, hasLength(1));
  });

  test('a pre-existing stored key is returned as-is', () async {
    store[DbKeyStore.storageKey] = 'pre-seeded-test-key';
    expect(await DbKeyStore().getOrCreateKey(), 'pre-seeded-test-key');
  });

  test('an empty stored value is treated as missing and replaced',
      () async {
    store[DbKeyStore.storageKey] = '';
    final key = await DbKeyStore().getOrCreateKey();
    expect(key, isNotEmpty);
    expect(store[DbKeyStore.storageKey], key);
  });
}
