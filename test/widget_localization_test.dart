import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/features/widget/zebra_widget_data.dart';
import 'package:zebra_guardian/features/widget/zebra_widget_snapshot.dart';
import 'package:zebra_guardian/l10n/app_language.dart';

/// Widget data layer localization (accessibility pass 2026-11-09,
/// audit item 5). The tile words and the sticker labels were built
/// from English constants, so a Spanish phone's home screen stayed
/// English. They now read from AppStrings; constructions without a
/// strings argument keep reading English, unchanged.
void main() {
  group('ZebraWidgetTiles.allFor', () {
    test('Spanish labels and subtitles, same ids and links', () {
      final es = ZebraWidgetTiles.allFor(AppStrings.es);
      expect(es.map((t) => t.label), ['Escanear', 'Registro rápido', 'Despensa', 'Hoy']);
      expect(es.map((t) => t.subtitle), [
        'Revisa un código de barras antes de comerlo',
        'Comida, síntoma o brote con un toque',
        'Lo seguro en tu estante',
        'Medicamentos, racha y el día de un vistazo',
      ]);
      expect(es.map((t) => t.id), ZebraWidgetTiles.all.map((t) => t.id));
      expect(
        es.map((t) => t.deepLink),
        ZebraWidgetTiles.all.map((t) => t.deepLink),
      );
    });

    test('English allFor matches the original constants', () {
      final en = ZebraWidgetTiles.allFor(AppStrings.en);
      expect(en.map((t) => t.label), ZebraWidgetTiles.all.map((t) => t.label));
      expect(
        en.map((t) => t.subtitle),
        ZebraWidgetTiles.all.map((t) => t.subtitle),
      );
    });

    test('symptom tile words follow the app language', () {
      final en = ZebraWidgetTiles.symptomFor(AppStrings.en);
      expect(en.label, 'Log a symptom');
      expect(en.subtitle, 'Straight to the symptom log, one tap');
      final es = ZebraWidgetTiles.symptomFor(AppStrings.es);
      expect(es.label, 'Registrar un síntoma');
      expect(es.subtitle, 'Directo al registro de síntomas, un toque');
      expect(es.id, 'symptom');
      expect(es.deepLink, ZebraWidgetTiles.symptom.deepLink);
    });
  });

  group('ZebraWidgetData labels', () {
    test('Spanish streak and next-med labels', () {
      expect(
        const ZebraWidgetData(streakDays: null, strings: AppStrings.es)
            .streakLabel,
        'Sin descuidos registrados',
      );
      expect(
        const ZebraWidgetData(streakDays: 0, strings: AppStrings.es)
            .streakLabel,
        'Descuido registrado hoy',
      );
      expect(
        const ZebraWidgetData(streakDays: 1, strings: AppStrings.es)
            .streakLabel,
        'Sin gluten: 1 día',
      );
      expect(
        const ZebraWidgetData(streakDays: 12, strings: AppStrings.es)
            .streakLabel,
        'Sin gluten: 12 días',
      );
      expect(
        const ZebraWidgetData(streakDays: 3, strings: AppStrings.es)
            .todaySubtitle,
        'No quedan medicamentos hoy',
      );
      expect(
        const ZebraWidgetData(
          streakDays: 3,
          nextMedTime: '8:00 PM',
          strings: AppStrings.es,
        ).todaySubtitle,
        'Siguiente medicamento: 8:00 PM',
      );
    });

    test('No strings argument still reads English', () {
      expect(const ZebraWidgetData(streakDays: 3).streakLabel,
          'Gluten-free: 3 days');
      expect(const ZebraWidgetData(streakDays: 3).todaySubtitle,
          'No meds left today');
    });
  });

  group('ZebraWidgetSnapshot labels', () {
    ZebraWidgetSnapshot snapshot(AppStrings? strings) => ZebraWidgetSnapshot(
          streakDays: 5,
          nextMedTime: '9:00 AM',
          dueCount: 1,
          mealsToday: 0,
          symptomsToday: 0,
          pantryCount: 2,
          pantryExpiring: 0,
          strings: strings,
        );

    test('Spanish snapshot labels follow the strings passed in', () {
      final snap = snapshot(AppStrings.es);
      expect(snap.streakLabel, 'Sin gluten: 5 días');
      expect(snap.nextMedLabel, 'Siguiente medicamento: 9:00 AM');
    });

    test('Default snapshot labels stay English', () {
      final snap = snapshot(null);
      expect(snap.streakLabel, 'Gluten-free: 5 days');
      expect(snap.nextMedLabel, 'Next med 9:00 AM');
    });
  });
}
