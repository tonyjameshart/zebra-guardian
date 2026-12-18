import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/features/import/pantry_photo.dart';
import 'package:zebra_guardian/features/import/receipt_text.dart';

// Sanitized OCR lines from Tony's receipt photo (2026-12-17).
// Payment/approval/ref/transaction lines are replaced with fakes
// to prove they are dropped; the photo itself is never published.
const receiptLines = [
  'GV KDNY BEAN 078742370850 F 0.92',
  'CRM CORN 024000163010 F 1.72',
  'GV KDNY BEAN 078742370850 F 0.92',
  'GRD TKY 93 072322565010 F 5.56',
  'GRD TKY 93 072322565010 F 5.56',
  'EGGS 18CT 078742148180 F 3.44',
  'CRM CORN 024000163010 F 1.72',
  'WICKLES RLSH 635617000020 F 4.12',
  'GV KDNY BEAN 078742370850 F 0.92',
  'SESAME OIL 011152068580 F 3.32',
  'OUI BLK CHRY 070470496540 F 1.82',
  'OUI COCONUT 070470496520 F 1.82',
  'OUI BLK CHRY 070470496540 F 1.82',
  'JUICE 078742122370 F 3.46',
  'GV CRANBERRY 078742066920 F 3.52',
  'APPLE JUICE 078742088190 F 2.37',
  'GREAT VALUE 078742181530 F 1.97',
  'HNYNUTCHEX 016000171060 F 3.76',
  'LAYS BBQ 028400199610 F 2.50',
  '13OZ GV RES 078742114530 F 2.47',
  'LAYS CLASSIC 028400199140 F 2.50',
  'ORG BANANAS 681131098950 F',
  '2.59 lb. @ 1.00 lb. / 0.68 1.76',
  'NERD TB 079200498190 F 1.34',
  'ST ROPES 041420048090 F 1.57',
  'ST ROPES 041420048090 F 1.57',
  'MMS MC CHR 040000645310 F 3.97',
  'MM MINIS BK 040000603160 F 5.47',
  'MMS MC CHR 040000645310 F 3.97',
  'NERD TB 079200498190 F 1.34',
  'SNACK NUTS 041570110620 F 6.94',
  'PUR ORIG8 073852294590 3.47',
  'THEATER BOX 071720539440 F 1.00',
  'THEATER BOX 071720539440 F 1.00',
  'CHOC CHECKOU 040000424310 F 1.57',
  'THEATER BOX 071720539440 F 1.00',
  'HT CINN APPL 070970475680 F 1.00',
  'HT CINN APPL 070970475680 F 1.00',
  'HOT TAMALES 070970475310 F 1.00',
  'HOT TAMALES 070970475310 F 1.00',
  'GV RF 2 GAL 078742351870 F 3.03',
  'FAIRLIFE 2 856312002770 F 5.32',
  'SUBTOTAL 104.53',
  'TAX 1.51',
  'TOTAL 106.04',
  'VISA TEND 106.04',
  'CHANGE DUE 0.00',
  'US DEBIT- 0000 I 0 APPR#000000',
  'REF # FAKE000000',
  'TRANS ID - 000000000000000',
];

void main() {
  test('exact receipt: UPC, duplicates merged, weighed, total', () {
    final items = parseReceiptLines(receiptLines);
    // 41 priced lines + bananas = 42 entries, duplicates merged.
    final totalQty = items.fold<double>(0, (sum, i) => sum + i.quantity);
    expect(items.length, greaterThanOrEqualTo(28));
    expect(totalQty, greaterThan(40));
    final beans = items.singleWhere((i) => i.upc == '078742370850');
    expect(beans.name, 'GV KDNY BEAN');
    expect(beans.quantity, 3);
    expect(beans.price, closeTo(2.76, 0.001));
    final bananas = items.singleWhere((i) => i.name.contains('BANANAS'));
    expect(bananas.quantity, closeTo(2.59, 0.001));
    expect(bananas.price, closeTo(1.76, 0.001));
    final hot = items.singleWhere((i) => i.name == 'HOT TAMALES');
    expect(hot.quantity, 2);
    // No garbled weighed item, no payment data anywhere.
    expect(items.any((i) => i.name.contains('2.59')), isFalse);
    expect(
      items.any((i) => i.raw.contains('VISA') || i.raw.contains('DEBIT')),
      isFalse,
    );
    final summary = parseReceiptSummary(receiptLines);
    expect(summary.subtotal, 104.53);
    expect(summary.tax, 1.51);
    expect(summary.total, 106.04);
    final eggs = items.singleWhere((i) => i.name.contains('EGGS'));
    expect(eggs.allergenHints, contains('egg'));
    final sesame = items.singleWhere((i) => i.name.contains('SESAME'));
    expect(sesame.allergenHints, contains('sesame'));
  });

  test('shelf/label multi extract: qty, expiry, gluten, allergen', () {
    final items = extractPantryItems([
      'Gluten-Free Oat Flour 2 pack',
      'Best by 03/15/2027',
      'Wheat Crackers',
      'Contains wheat, milk',
      'Rice Cakes x3',
      'Rice Cakes x3',
    ]);
    expect(items.length, greaterThanOrEqualTo(3));
    expect(items.any((i) => i.glutenFreeClaim), isTrue);
    expect(items.any((i) => i.glutenRisk), isTrue);
    final rice = items.singleWhere((i) => i.name.contains('Rice'));
    expect(rice.quantity, 6);
    expect(items.first.expiryDate?.year, 2027);
  });

  test('shelf + spice photos: many items, Wheat Chex flagged', () {
    final shelf = extractPantryItems([
      'BLUEY by KIX',
      'KIX',
      'HUNGRY JACK Mashed Potatoes',
      'Rice Chex',
      'Corn Chex',
      'Wheat Chex',
      'Nutrition Facts',
      'Calories 210 270',
      'INSTANT HOT COCOA MIX',
      'Freeze Dried Strawberry Fruit Crisps',
    ]);
    expect(shelf.length, greaterThanOrEqualTo(7));
    final wheat = shelf.singleWhere((i) => i.name.contains('Wheat'));
    expect(wheat.glutenRisk, isTrue);
    expect(shelf.any((i) => i.name.contains('Calories')), isFalse);
    final spices = extractPantryItems([
      'CHILE LIME SEASONING BLEND',
      'Ranch SEASONING BLEND',
      'UMAMI SEASONING BLEND',
      'GARLIC SEASONING BLEND',
      'Cumin Seed',
      'Curry Powder Mild',
      'Dill Weed',
      'Cardamom',
      'Celery Salt',
      'ALL NATURAL',
      'NO. 141',
    ]);
    expect(spices.length, greaterThanOrEqualTo(8));
    expect(spices.any((i) => i.needsCheck), isTrue);
  });
}
