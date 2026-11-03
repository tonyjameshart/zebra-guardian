import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/features/import/pantry_photo.dart';
import 'package:zebra_guardian/features/import/pharmacy_medications.dart';

void main() {
  test('pantry guess finds the product name and best-by date', () {
    final guess = guessPantryFromLines(const [
      'CRUNCHY',
      'Peanut Butter',
      'NET WT 16 OZ (454g)',
      'Nutrition Facts',
      'Serving size 2 tbsp',
      'Ingredients: peanuts, salt',
      'BEST BY 03/14/2027',
      '8 12345 67890 1',
    ]);
    expect(guess.name, 'CRUNCHY');
    expect(guess.expiryDate, DateTime(2027, 3, 14));
    expect(guess.lines.length, 8);
  });

  test('pantry guess handles a month-year expiry and no date', () {
    final dated = guessPantryFromLines(const [
      'Rice Cakes',
      'USE BY DEC 2026',
    ]);
    expect(dated.name, 'Rice Cakes');
    expect(dated.expiryDate, DateTime(2026, 12, 31));

    final undated = guessPantryFromLines(const ['Oat Milk']);
    expect(undated.name, 'Oat Milk');
    expect(undated.expiryDate, isNull);
  });

  test('pharmacy parser reads a two-med sheet', () {
    final meds = parsePharmacyMedications(const [
      'Corner Pharmacy',
      '401-555-0100',
      'Patient: J Doe',
      'Rx 1234567',
      'ATORVASTATIN 20 MG TABLET',
      'Take 1 tablet by mouth every evening',
      'Qty 90',
      'Refills: 3',
      'CETIRIZINE 10 MG TABLET',
      'Take 1 tablet by mouth once daily as needed for allergies',
      'Discard after 01/01/2027',
    ]);
    expect(meds.length, 2);
    expect(meds[0].name, 'ATORVASTATIN');
    expect(meds[0].times, ['21:00']);
    expect(meds[1].name, 'CETIRIZINE');
    expect(meds[1].asNeeded, isTrue);
    expect(meds[1].times, isEmpty);
  });

  test('pharmacy parser returns empty for non-medication text', () {
    expect(
      parsePharmacyMedications(const ['Thank you for shopping', 'Receipt']),
      isEmpty,
    );
  });
}
