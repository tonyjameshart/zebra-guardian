import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/segmented_choice.dart';

void main() {
  Future<void> pumpChoice(
    WidgetTester tester, {
    required List<String> labels,
    required Brightness brightness,
  }) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: brightness),
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 800),
            textScaler: TextScaler.linear(2),
          ),
          child: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: SegmentedChoice<int>(
                options: [
                  for (var i = 0; i < labels.length; i++)
                    SegmentedChoiceOption(
                      value: i,
                      label: labels[i],
                      icon: Icons.description_outlined,
                    ),
                ],
                selected: 0,
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  for (final brightness in Brightness.values) {
    testWidgets(
      'export labels never wrap mid-word at 320dp, 2x text, $brightness',
      (tester) async {
        await pumpChoice(
          tester,
          labels: const ['Report', 'FHIR R4', 'CSV', 'Quality'],
          brightness: brightness,
        );
        expect(tester.takeException(), isNull);
        for (final label in ['Report', 'FHIR R4', 'CSV', 'Quality']) {
          final finder = find.text(label);
          expect(finder, findsOneWidget);
          final text = tester.widget<Text>(finder);
          expect(text.maxLines, 1);
          expect(text.softWrap, isFalse);
          // Single line: rendered height stays one line tall even
          // at 2x text (FittedBox scales down, never wraps).
          expect(tester.getSize(finder).height, lessThan(60));
          // Touch target at least 56dp tall.
          final tile = find.ancestor(
            of: finder,
            matching: find.byType(InkWell),
          );
          expect(tester.getSize(tile).height, greaterThanOrEqualTo(56));
        }
      },
    );

    testWidgets(
      'Spanish long labels stay one line at 320dp, 2x text, $brightness',
      (tester) async {
        await pumpChoice(
          tester,
          labels: const [
            'Todo el historial',
            'Últimos 30 días',
            'Últimos 14 días',
          ],
          brightness: brightness,
        );
        expect(tester.takeException(), isNull);
        for (final label in [
          'Todo el historial',
          'Últimos 30 días',
          'Últimos 14 días',
        ]) {
          final finder = find.text(label);
          expect(finder, findsOneWidget);
          expect(tester.widget<Text>(finder).softWrap, isFalse);
          expect(tester.getSize(finder).height, lessThan(60));
        }
      },
    );
  }

  testWidgets('tapping an option reports its value', (tester) async {
    int? picked;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SegmentedChoice<int>(
            options: const [
              SegmentedChoiceOption(value: 1, label: 'English'),
              SegmentedChoiceOption(value: 2, label: 'Español'),
            ],
            selected: 1,
            onChanged: (value) => picked = value,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Español'));
    expect(picked, 2);
  });
}
