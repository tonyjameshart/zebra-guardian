import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/features/evidence/daily_report.dart';
import 'package:zebra_guardian/features/evidence/doctor_report_pdf.dart';
import 'package:zebra_guardian/features/log/conversational_capture_parser.dart';
import 'package:zebra_guardian/features/log/log_shared.dart';

/// Regressions from the 2026-12-06 scenario test and the
/// 2026-12-09 voice report: the printed report dropped Pain,
/// Bristol, and notes; a dictated "diarrhea" matched nothing;
/// meal defaults mislabeled the record.
void main() {
  test('dictated diarrhea variants parse to the diarrhea symptom', () {
    for (final text in [
      'Diarrhea.',
      'diarrhoea',
      'diarrea',
      'loose stools',
      'watery stool',
    ]) {
      final result = ConversationalCaptureParser.parse(text);
      expect(
        result.symptoms.map((s) => s.name),
        contains('diarrhea'),
        reason: text,
      );
    }
    expect(
      ConversationalCaptureParser.parse('bloated').symptoms.single.name,
      'bloating',
    );
  });

  test('meal type default follows the time of day', () {
    expect(mealTypeForTime(DateTime(2026, 12, 9, 8)), 'Breakfast');
    expect(mealTypeForTime(DateTime(2026, 12, 9, 12)), 'Lunch');
    expect(mealTypeForTime(DateTime(2026, 12, 9, 19)), 'Dinner');
  });

  test('daily report model carries pain, bristol, and notes', () {
    final day = DateTime(2026, 12, 9);
    final model = buildDailyReportModel(
      displayName: '',
      day: day,
      symptoms: [
        SymptomEntry(
          id: 's1',
          timestamp: DateTime(2026, 12, 9, 9),
          symptom: 'Headache',
          severity: 3,
          notes: 'started at nine',
        ),
      ],
      medications: const [],
      meals: [
        MealEntry(
          id: 'm1',
          timestamp: DateTime(2026, 12, 9, 12),
          mealType: 'Lunch',
          foods: const ['rice'],
          glutenFree: false,
          ateOut: false,
          notes: 'small portion',
        ),
      ],
      vitals: const [],
      pains: [
        PainEntry(id: 'p1', timestamp: DateTime(2026, 12, 9, 10), level: 6),
      ],
      bristols: [
        BristolEntry(
          id: 'b1',
          timestamp: DateTime(2026, 12, 9, 11),
          type: 7,
          color: 'dark_brown',
        ),
      ],
      generatedAt: DateTime(2026, 12, 9, 21),
    );
    expect(model.patientLine, 'Patient');
    expect(model.symptomRows.single[1], contains('started at nine'));
    expect(model.mealLines.single, contains('small portion'));
    expect(model.mealLines.single, isNot(contains('gluten-free')));
    expect(model.painLines.single, contains('level 6 of 10'));
    expect(model.bristolLines.single, contains('type 7 of 7'));
  });

  test('doctor report model carries pain and bristol', () {
    final model = buildDoctorReportModel(
      displayName: 'Tony Hart',
      symptoms: const [],
      meals: const [],
      findings: const [],
      generatedAt: DateTime(2026, 12, 9),
      pains: [PainEntry(id: 'p1', timestamp: DateTime(2026, 12, 9), level: 4)],
      bristols: [
        BristolEntry(id: 'b1', timestamp: DateTime(2026, 12, 9), type: 3),
      ],
    );
    expect(model.patientLine, 'Patient: Tony Hart');
    expect(model.painLines.single, contains('level 4 of 10'));
    expect(model.bristolLines.single, contains('type 3 of 7'));
  });
}
