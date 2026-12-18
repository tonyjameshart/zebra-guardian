import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/features/import/barcode_merge.dart';
import 'package:zebra_guardian/features/import/pantry_photo.dart';

void main() {
  group('normalizeBarcodeValue', () {
    test('UPC-A and zero-padded EAN-13 normalize together', () {
      // Tony receipt beans UPC from the v46 sanitized fixture.
      expect(normalizeBarcodeValue('036000291452'), '036000291452');
      expect(normalizeBarcodeValue('0036000291452'), '036000291452');
      expect(normalizeBarcodeValue('0360 0029 1452'), '036000291452');
    });

    test('bad check digit is dropped, never guessed', () {
      expect(normalizeBarcodeValue('036000291453'), isNull);
      expect(normalizeBarcodeValue('12345'), isNull);
      expect(normalizeBarcodeValue(''), isNull);
      expect(normalizeBarcodeValue('https://example.com'), isNull);
    });

    test('EAN-8 valid code survives', () {
      expect(normalizeBarcodeValue('96385074'), '96385074');
      expect(normalizeBarcodeValue('96385075'), isNull);
    });
  });

  test('dedupe across frames/photos keeps first-seen order', () {
    expect(
      dedupeBarcodes([
        '036000291452',
        '0036000291452', // same product, EAN spelling
        '96385074',
        '036000291452', // same frame again
        'garbage!!',
      ]),
      ['036000291452', '96385074'],
    );
  });

  test('merge: match raises confidence, unmatched becomes row', () {
    final items = [
      const PantryCaptureItem(
        name: 'GV BLACK BEANS',
        quantity: 3,
        upc: '0036000291452',
        confidence: 0.8,
      ),
      const PantryCaptureItem(name: 'Wheat Chex', confidence: 0.7),
    ];
    final merged = mergeBarcodesIntoItems(items, [
      '036000291452',
      '96385074',
      '96385074',
    ]);
    expect(merged.length, 3);
    expect(merged[0].quantity, 3); // never inflated by frame count
    expect(merged[0].upc, '036000291452');
    expect(merged[0].confidence, 0.98);
    expect(merged[2].name, 'Barcode 96385074');
    expect(merged[2].needsCheck, isTrue);
  });
}
