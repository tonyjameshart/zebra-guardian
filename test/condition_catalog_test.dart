import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/features/packs/condition_pack.dart';

void main() {
  group('condition catalog packs (item 7)', () {
    test('the five catalog packs are selectable', () {
      for (final id in ['cvid', 'eds', 'mastocytosis', 'marfan', 'loeys_dietz']) {
        expect(packById(id).id, id, reason: '$id resolves to its own pack');
      }
      expect(allPacks, hasLength(8));
    });

    test('every pack ships EN symptoms with a parallel ES label', () {
      for (final pack in allPacks) {
        expect(pack.symptomOptions, isNotEmpty, reason: pack.id);
        expect(pack.factorOptions, isNotEmpty, reason: pack.id);
        expect(
          pack.symptomOptionsEs.length,
          pack.symptomOptions.length,
          reason: '${pack.id} ES labels parallel EN symptoms',
        );
        for (var i = 0; i < pack.symptomOptions.length; i++) {
          expect(pack.symptomLabelEs(i), pack.symptomOptionsEs[i]);
        }
      }
    });

    test('catalog deepening landed in POTS and celiac', () {
      expect(potsPack.symptomOptions, contains('Heat intolerance'));
      expect(celiacPack.symptomOptions, contains('Mouth sores'));
      expect(cvidPack.symptomOptions, contains('Recurrent sinus infections'));
      expect(edsPack.symptomOptions, contains('Joint instability'));
      expect(mastocytosisPack.allTriggers, contains('Insect stings'));
    });
  });
}
