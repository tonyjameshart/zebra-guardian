import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/features/log/log_shared.dart';
import 'package:zebra_guardian/features/packs/condition_pack.dart';

void main() {
  group('merged symptom options (T2, scope §4.3)', () {
    test('a single pack merges to its own list', () {
      expect(
        mergedSymptomOptions({'celiac'}),
        packById('celiac').symptomOptions,
      );
    });

    test('a second pack adds its symptoms; shared ones appear once', () {
      final merged = mergedSymptomOptions({'celiac', 'pots'});
      expect(merged, contains('Bloating')); // celiac only
      expect(merged, contains('Dizziness')); // pots only
      expect(merged.where((s) => s == 'Fatigue'), hasLength(1));
      expect(merged.where((s) => s == 'Brain fog'), hasLength(1));
      expect(merged.where((s) => s == 'Headache'), hasLength(1));
      expect(merged.where((s) => s == 'Nausea'), hasLength(1));
      // Display order: celiac first, then pots-only symptoms after.
      expect(
        merged.indexOf('Bloating'),
        lessThan(merged.indexOf('Dizziness')),
      );
    });

    test('unknown pack ids contribute nothing', () {
      expect(
        mergedSymptomOptions({'celiac', 'not-a-pack'}),
        packById('celiac').symptomOptions,
      );
      expect(mergedSymptomOptions({'not-a-pack'}), isEmpty);
      expect(mergedSymptomOptions({}), isEmpty);
    });

    test('all nine packs merge without duplicates', () {
      final merged = mergedSymptomOptions({
        for (final pack in allPacks) pack.id,
      });
      final lowered = merged.map((s) => s.toLowerCase()).toList();
      expect(lowered.toSet(), hasLength(lowered.length));
      expect(merged, contains('Fever')); // yao only
      expect(merged.where((s) => s == 'Fatigue'), hasLength(1));
      expect(merged.where((s) => s == 'Joint pain'), hasLength(1));
      expect(merged.where((s) => s == 'Diarrhea'), hasLength(1));
    });
  });

  group('merged factor options (T2, scope §4.3)', () {
    test('factors merge the same way as symptoms', () {
      final merged = mergedFactorOptions({'celiac', 'pots'});
      expect(merged, contains('Ate out')); // celiac only
      expect(merged, contains('Stood up quickly')); // pots only
      expect(merged.where((s) => s == 'Poor sleep'), hasLength(1));
      expect(merged.where((s) => s == 'High stress'), hasLength(1));
      expect(merged.where((s) => s == 'Travel day'), hasLength(1));
      expect(
        merged.indexOf('Ate out'),
        lessThan(merged.indexOf('Stood up quickly')),
      );
    });

    test('unknown pack ids contribute nothing to factors either', () {
      expect(
        mergedFactorOptions({'celiac', 'not-a-pack'}),
        packById('celiac').factorOptions,
      );
    });
  });

  group('Spanish first-match labels (T2, scope §4.3)', () {
    test('symptom label comes from the first active pack that defines it', () {
      expect(mergedSymptomLabelEs({'celiac', 'pots'}, 'Fatigue'), 'Fatiga');
      expect(
        mergedSymptomLabelEs({'pots', 'eds'}, 'Joint instability'),
        'Inestabilidad articular',
      );
      expect(
        mergedSymptomLabelEs({'celiac'}, 'Dizziness'),
        'Dizziness', // no active pack defines it: canonical back
      );
    });

    test('factor label comes from the first active pack that defines it', () {
      expect(
        mergedFactorLabelEs({'celiac', 'cvid'}, 'Treatment day'),
        'Día de tratamiento',
      );
      expect(
        mergedFactorLabelEs({'celiac'}, 'Treatment day'),
        'Treatment day', // celiac does not define it
      );
      expect(
        mergedFactorLabelEs({'mcas'}, 'Aged cheese'),
        'Queso curado', // watchlist trigger label via labelEsFor
      );
      expect(
        mergedFactorLabelEs({'celiac'}, 'Not a factor'),
        'Not a factor',
      );
    });
  });

  group('off-pack symptoms resurface (T2, scope §4.5)', () {
    test('a symptom from a toggled-off pack comes back as a chip', () {
      final listed = mergedSymptomOptions({'celiac'});
      final resurfaced = previousUnlistedSymptoms(
        listedSymptoms: listed,
        historySymptoms: ['Dizziness', 'Fatigue', 'Bloating'],
      );
      // Dizziness is POTS-only: logged while POTS was active, now off.
      expect(resurfaced, ['Dizziness']);
    });

    test('most recent first, up to 12, deduplicated case-insensitively', () {
      final history = [
        'Custom one',
        'Fatigue',
        'custom one',
        'CUSTOM ONE',
        'Custom two',
        ...List.generate(15, (i) => 'Extra $i'),
      ];
      final resurfaced = previousUnlistedSymptoms(
        listedSymptoms: mergedSymptomOptions({'celiac'}),
        historySymptoms: history,
      );
      expect(resurfaced.first, 'Custom one');
      expect(resurfaced, contains('Custom two'));
      expect(resurfaced, hasLength(12));
      expect(
        resurfaced.where((s) => s.toLowerCase() == 'custom one'),
        hasLength(1),
      );
    });

    test('nothing resurfaces when history is all listed', () {
      expect(
        previousUnlistedSymptoms(
          listedSymptoms: mergedSymptomOptions({'celiac', 'pots'}),
          historySymptoms: ['Fatigue', 'Dizziness', 'Bloating'],
        ),
        isEmpty,
      );
    });
  });
}
