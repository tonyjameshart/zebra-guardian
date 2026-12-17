import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/encrypted_file_store.dart';
import 'package:zebra_guardian/features/billing/entitlement.dart';

void main() {
  test('C1 encrypted file roundtrip and legacy migration', () async {
    final dir = await Directory.systemTemp.createTemp('zg38');
    addTearDown(() => dir.delete(recursive: true));
    final store = EncryptedFileStore(testKey: List<int>.generate(32, (i) => i));
    final f = File('${dir.path}/x.pdf');
    await store.write(f, [1, 2, 3, 4]);
    expect(await f.readAsBytes(), isNot([1, 2, 3, 4]));
    expect(await store.read(f), [1, 2, 3, 4]);
    final legacy = File('${dir.path}/legacy.jpg');
    await legacy.writeAsBytes([9, 8, 7]);
    expect(await store.read(legacy), [9, 8, 7]);
    expect(store.isEncrypted(await legacy.readAsBytes()), isTrue);
  });
  test('H8 lifetime not forced by default', () {
    expect(kForceLifetimeEntitlement, isFalse);
    expect(resolveEntitlement(const []).tier, EntitlementTier.free);
  });
  test('H9 manifest disables auto backup', () {
    final m = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    expect(m, contains('android:allowBackup="false"'));
    expect(m, contains('dataExtractionRules'));
  });
  test('CI flutter pinned', () {
    expect(
      File('.gitlab-ci.yml').readAsStringSync(),
      contains('flutter:3.47.8'),
    );
  });
}
