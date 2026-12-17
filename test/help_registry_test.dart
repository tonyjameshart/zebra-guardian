import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/features/help/help.dart';

/// Help registry completeness, EN/ES parity, Android/iOS parity,
/// and search (v41). The page inventory is the v40 code sweep:
/// every *Page/*Sheet in lib/ must map to a help entry.
void main() {
  final entries = HelpRegistry.entries;

  test('registry is comprehensive and ids are unique kebab-case', () {
    expect(entries.length, greaterThanOrEqualTo(120));
    final ids = entries.map((e) => e.id).toList();
    expect(ids.toSet().length, ids.length, reason: 'duplicate help ids');
    for (final id in ids) {
      expect(id, matches(RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$')), reason: id);
    }
  });

  test('every page/sheet in the code inventory has help', () {
    expect(kHelpPageInventory.length, greaterThanOrEqualTo(52));
    for (final row in kHelpPageInventory.entries) {
      expect(
        HelpRegistry.byId(row.value),
        isNotNull,
        reason: '${row.key} -> ${row.value}',
      );
    }
    // Spot-pin the five tabs and the surfaces users ask about.
    for (final page in [
      'TodayPage',
      'LogHubPage',
      'PantryPage',
      'InsightsPage',
      'CarePage',
      'OnboardingPage',
      'ScanPage',
      'ProfilePage',
      'MedicationHubPage',
      'AssessmentsPage',
      'ZaraSheet',
    ]) {
      expect(kHelpPageInventory, contains(page), reason: page);
    }
  });

  test('every category and Zara context is covered', () {
    for (final category in HelpCategory.values) {
      expect(
        HelpRegistry.byCategory(category),
        isNotEmpty,
        reason: category.name,
      );
    }
    for (final context in HelpZaraContext.all) {
      expect(HelpRegistry.forZaraContext(context), isNotEmpty, reason: context);
    }
    for (final entry in entries) {
      expect(
        HelpZaraContext.all,
        contains(entry.zaraContext),
        reason: entry.id,
      );
    }
  });

  test('EN/ES parity: no empty or copied-over Spanish', () {
    for (final e in entries) {
      for (final text in [
        e.titleEn,
        e.titleEs,
        e.bodyEn,
        e.bodyEs,
        ...e.stepsEn,
        ...e.stepsEs,
        ...e.tipsEn,
        ...e.tipsEs,
        ...e.keywordsEn,
        ...e.keywordsEs,
        ...e.platformNotesEn,
        ...e.platformNotesEs,
      ]) {
        expect(text.trim(), isNotEmpty, reason: e.id);
      }
      expect(e.titleEs, isNot(e.titleEn), reason: e.id);
      expect(e.bodyEs, isNot(e.bodyEn), reason: e.id);
      expect(e.stepsEs.length, e.stepsEn.length, reason: e.id);
      expect(e.stepsEn.length, greaterThanOrEqualTo(2), reason: e.id);
      expect(e.tipsEs.length, e.tipsEn.length, reason: e.id);
      expect(e.keywordsEn, isNotEmpty, reason: e.id);
      expect(e.keywordsEs, isNotEmpty, reason: e.id);
      expect(e.platformNotesEs.length, e.platformNotesEn.length, reason: e.id);
    }
  });

  test('related ids resolve and never self-reference', () {
    for (final e in entries) {
      for (final related in e.relatedIds) {
        expect(related, isNot(e.id), reason: e.id);
        expect(
          HelpRegistry.byId(related),
          isNotNull,
          reason: '${e.id} -> $related',
        );
      }
    }
  });

  test('Android/iOS parity matrix: differences are labelled', () {
    final matrix = HelpRegistry.parityMatrix;
    expect(matrix.length, entries.length);
    var identical = 0;
    for (final e in entries) {
      switch (e.parity) {
        case HelpParity.identical:
          identical++;
          expect(e.platform, HelpPlatform.all, reason: e.id);
        case HelpParity.labelledDifference:
          // Same flow both platforms; notes must name both.
          expect(e.platform, HelpPlatform.all, reason: e.id);
          final notes = e.platformNotesEn.join(' ');
          expect(notes, contains('Android'), reason: e.id);
          expect(notes, contains('iOS'), reason: e.id);
          final notesEs = e.platformNotesEs.join(' ');
          expect(notesEs, contains('Android'), reason: e.id);
          expect(notesEs, contains('iOS'), reason: e.id);
        case HelpParity.platformOnly:
          expect(e.platform, isNot(HelpPlatform.all), reason: e.id);
          // The absent platform is named, never silently missing.
          final notes = e.platformNotesEn.join(' ');
          expect(notes, contains('Android'), reason: e.id);
          expect(notes, contains('iOS'), reason: e.id);
      }
    }
    // Parity is the norm: most topics are identical both platforms.
    expect(identical, greaterThan(entries.length ~/ 2));
  });

  test('platform filter keeps all-platform topics, drops others', () {
    final android = HelpRegistry.search('', platform: HelpPlatform.android);
    final ios = HelpRegistry.search('', platform: HelpPlatform.ios);
    expect(android.map((e) => e.id), contains('home-widgets-android'));
    expect(android.map((e) => e.id), contains('health-connect-android'));
    expect(android.map((e) => e.id), isNot(contains('healthkit-ios')));
    expect(ios.map((e) => e.id), contains('healthkit-ios'));
    expect(ios.map((e) => e.id), isNot(contains('home-widgets-android')));
    expect(ios.map((e) => e.id), contains('pantry-scan-barcode'));
  });

  test('search: English, Spanish, accents, keywords, filters', () {
    expect(HelpRegistry.search('barcode').first.id, 'pantry-scan-barcode');
    // Spanish query works, accents optional.
    expect(
      HelpRegistry.search('código de barras').first.id,
      'pantry-scan-barcode',
    );
    expect(
      HelpRegistry.search('codigo barras').first.id,
      'pantry-scan-barcode',
    );
    expect(
      HelpRegistry.search('dictado voz').map((e) => e.id),
      contains('voice-dictation'),
    );
    expect(
      HelpRegistry.search('backup password').map((e) => e.id),
      contains('care-backup-export'),
    );
    expect(
      HelpRegistry.search('copia contraseña').map((e) => e.id),
      contains('care-backup-export'),
    );
    // Category and Zara-context filters compose with search.
    final pantry = HelpRegistry.search('scan', category: HelpCategory.pantry);
    expect(pantry, isNotEmpty);
    expect(pantry.every((e) => e.category == HelpCategory.pantry), isTrue);
    final context = HelpRegistry.search(
      '',
      zaraContext: HelpZaraContext.pantryScan,
    );
    expect(context.map((e) => e.id), contains('pantry-scan-barcode'));
    expect(context.every((e) => e.zaraContext == 'pantryScan'), isTrue);
    expect(HelpRegistry.search('zzzznotaword'), isEmpty);
    expect(HelpRegistry.search('').length, entries.length);
  });

  test('no pricing, diagnosis, or dosing advice in help copy', () {
    const banned = [
      r'$',
      'per month',
      'per year',
      '/month',
      'pricing',
      'you should take',
      'recommended dose',
      'we diagnose',
      'diagnoses you',
      'we prescribe',
      'debes tomar',
      'dosis recomendada',
      'te diagnosticamos',
    ];
    for (final e in entries) {
      final all = [
        e.titleEn,
        e.titleEs,
        e.bodyEn,
        e.bodyEs,
        ...e.stepsEn,
        ...e.stepsEs,
        ...e.tipsEn,
        ...e.tipsEs,
      ].join(' ').toLowerCase();
      for (final phrase in banned) {
        expect(
          all,
          isNot(contains(phrase)),
          reason: '${e.id} contains "$phrase"',
        );
      }
    }
  });
}
