import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/features/packs/condition_pack.dart';

void main() {
  group('condition catalog packs (item 7)', () {
    test('the catalog packs are selectable', () {
      for (final id in [
        'cvid',
        'eds',
        'mastocytosis',
        'marfan',
        'loeys_dietz',
        'yao',
      ]) {
        expect(packById(id).id, id, reason: '$id resolves to its own pack');
      }
      expect(allPacks, hasLength(10));
    });
    test('yao is the ninth pack with its full vocabulary', () {
      expect(allPacks[8].id, 'yao');
      final yao = packById('yao');
      expect(yao.id, 'yao');
      expect(yao.name, 'Yao syndrome');
      expect(yao.symptomOptions, hasLength(26));
      expect(yao.factorOptions, hasLength(9));
      expect(yao.symptomOptionsEs, hasLength(26));
      expect(yao.factorOptionsEs, hasLength(9));
      expect(yao.symptomOptions, contains('Erythematous rash'));
      expect(yao.symptomOptions, contains('Ankle or foot swelling'));
      expect(yao.factorOptions, contains('Steroid course'));
      expect(yao.factorOptions, contains('Vaccination'));
      final ids = allPacks.map((p) => p.id).toList();
      expect(ids.toSet(), hasLength(ids.length), reason: 'pack ids are unique');
    });

    test('long COVID is the tenth pack, with its full vocabulary', () {
      expect(allPacks.last.id, 'long_covid');
      final lc = packById('long_covid');
      expect(lc.id, 'long_covid');
      expect(lc.name, 'Long COVID');
      expect(lc.symptomOptions, hasLength(23));
      expect(lc.factorOptions, hasLength(9));
      expect(lc.symptomOptionsEs, hasLength(23));
      expect(lc.factorOptionsEs, hasLength(9));
      expect(lc.symptomOptions, contains('Post-exertional malaise'));
      expect(lc.symptomOptions, contains('Brain fog'));
      expect(lc.factorOptions, contains('Physical exertion'));
      expect(lc.factorOptions, contains('Mental exertion'));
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

    test('label getters fall back safely out of range (pack-list guard)', () {
      // A pack whose Spanish lists are shorter than the English ones:
      // index 1 is valid in English only, index 3 is out of both.
      const shortEs = ConditionPack(
        id: 'test-short-es',
        name: 'Test',
        symptomOptions: ['One', 'Two', 'Three'],
        symptomOptionsEs: ['Uno'],
        factorOptions: ['Alpha', 'Beta'],
        factorOptionsEs: [],
      );
      expect(shortEs.symptomLabelEs(0), 'Uno');
      expect(shortEs.symptomLabelEs(1), 'Two');
      expect(shortEs.symptomLabelEs(3), '');
      expect(shortEs.symptomLabelEs(-1), '');
      expect(shortEs.factorLabelEs(0), 'Alpha');
      expect(shortEs.factorLabelEs(1), 'Beta');
      expect(shortEs.factorLabelEs(2), '');
      expect(shortEs.factorLabelEs(-1), '');

      const category = TriggerCategory(
        name: 'Test',
        triggers: ['X', 'Y'],
        triggersEs: ['X-es'],
      );
      expect(category.triggerLabelEs(0), 'X-es');
      expect(category.triggerLabelEs(1), 'Y');
      expect(category.triggerLabelEs(2), '');
      expect(category.triggerLabelEs(-1), '');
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
