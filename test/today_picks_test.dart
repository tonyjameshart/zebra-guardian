import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/features/today/today_picks.dart';
import 'package:zebra_guardian/l10n/app_language.dart';

Widget wrap(Widget child, {bool spanish = false}) {
  return MaterialApp(
    home: AppStringsScope(
      language: spanish ? AppLanguage.spanish : AppLanguage.english,
      child: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

void main() {
  testWidgets('tasks show done and pending circles', (tester) async {
    await tester.pumpWidget(
      wrap(
        TodayTasksCard(
          tasks: [
            TodayTask(
              title: 'Check-in',
              subtitle: 'How do you feel?',
              done: true,
              onTap: () {},
            ),
            TodayTask(
              title: 'Track mood',
              subtitle: 'How is your mood?',
              done: false,
              onTap: () {},
            ),
          ],
        ),
      ),
    );
    expect(find.text("Today's tasks"), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.byIcon(Icons.radio_button_unchecked), findsOneWidget);
  });

  testWidgets('question of day rotates and saves answer', (tester) async {
    String? savedQ;
    String? savedA;
    final day = DateTime(2026, 12, 17);
    await tester.pumpWidget(
      wrap(
        QuestionOfDayCard(
          now: day,
          onSave: (q, a) async {
            savedQ = q;
            savedA = a;
          },
        ),
      ),
    );
    final q = QuestionOfDayCard.questionFor(day, spanish: false);
    expect(find.text(q), findsOneWidget);
    expect(
      QuestionOfDayCard.questionFor(
        day.add(const Duration(days: 1)),
        spanish: false,
      ),
      isNot(q),
    );
    await tester.enterText(find.byType(TextField), 'Rest helped');
    await tester.tap(find.text('Save answer'));
    await tester.pump();
    expect(savedQ, q);
    expect(savedA, 'Rest helped');
  });

  testWidgets('text and talk buttons fire, Spanish labels', (tester) async {
    var text = 0;
    var talk = 0;
    await tester.pumpWidget(
      wrap(
        TextTalkButtons(onText: () => text++, onTalk: () => talk++),
        spanish: true,
      ),
    );
    await tester.tap(find.text('Escribir'));
    await tester.tap(find.text('Hablar'));
    expect(text, 1);
    expect(talk, 1);
  });

  testWidgets('week strip renders Mon-Sun with today ring', (tester) async {
    await tester.pumpWidget(
      wrap(const WeekStrip(loggedWeekdays: {1, 3}, todayWeekday: 4)),
    );
    expect(tester.takeException(), isNull);
    for (final letter in ['M', 'T', 'W', 'F', 'S']) {
      expect(find.text(letter), findsWidgets);
    }
  });

  testWidgets('pacing lesson opens, listen honest, complete saves', (
    tester,
  ) async {
    var completed = 0;
    await tester.pumpWidget(
      wrap(
        PacingLessonCard(completed: false, onComplete: () async => completed++),
      ),
    );
    expect(
      find.textContaining('Rest Before the Warning Light'),
      findsOneWidget,
    );
    await tester.tap(find.byType(ListTile));
    await tester.pumpAndSettle();
    expect(find.textContaining('6 min read'), findsWidgets);
    expect(find.textContaining('Listen: not available yet'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Mark complete'), 200);
    await tester.tap(find.text('Mark complete'));
    await tester.pump();
    expect(completed, 1);
    expect(find.text('Completed'), findsOneWidget);
  });
}
