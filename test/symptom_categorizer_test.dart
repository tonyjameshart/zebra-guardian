import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/patterns/symptom_categorizer.dart';

void main() {
  final categorizer = SymptomCategorizer();

  test('categorizes common labels', () {
    expect(categorizer.categorize('Bloating'), 'gastrointestinal');
    expect(categorizer.categorize('Fatigue'), 'energy');
    expect(categorizer.categorize('Brain fog'), 'neurological');
    expect(categorizer.categorize('Skin rash'), 'skin');
    expect(categorizer.categorize('Migraine'), 'pain');
  });

  test('matching is case-insensitive (the GG_PRO fix)', () {
    expect(categorizer.categorize('bloating'), 'gastrointestinal');
    expect(categorizer.categorize('BLOATING'), 'gastrointestinal');
  });

  test('unknown labels fall through to other', () {
    expect(categorizer.categorize('Something unlisted'), 'other');
  });
}
