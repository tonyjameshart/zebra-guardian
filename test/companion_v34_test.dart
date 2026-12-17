import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/models/episode.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/features/companion/companion_models.dart';
import 'package:zebra_guardian/features/log/conversational_capture_parser.dart';

void main() {
  final now = DateTime(2026, 12, 16, 12);
  SymptomEntry sym(String name, int sev, DateTime at, {String site = ''}) =>
      SymptomEntry(
        id: '$name-${at.microsecondsSinceEpoch}',
        timestamp: at,
        symptom: name,
        severity: sev,
        bodySite: site,
      );

  test('glance is transparent: spoons can go negative', () {
    final g = computeTodayGlance(
      now: now,
      sleep: [
        SleepEntry(
          id: 's1',
          startedAt: now.subtract(const Duration(hours: 13)),
          endedAt: now.subtract(const Duration(hours: 6)),
        ),
      ],
      energy: [
        EnergyEntry(id: 'e1', timestamp: now, activity: 'Shopping', spoons: 14),
      ],
      spoonBudget: 12,
      symptoms: [sym('Fatigue', 4, now)],
      flares: const [],
      weather: const [],
    );
    expect(g.sleepHours, 7);
    expect(g.spoonsLeft, -2);
    expect(g.overBudget, isTrue);
    expect(g.worstSeverityToday, 4);
  });

  test('CSV export includes every kind and escapes commas', () {
    final csv = buildLogsCsv(
      symptoms: [sym('Pain, bad', 3, now, site: 'back')],
      sleep: const [],
      energy: const [],
      weather: const [],
      customLogs: const [],
      flares: const [],
    );
    expect(csv, contains('timestamp,kind,name,value,detail,notes'));
    expect(csv, contains('"Pain, bad"'));
    expect(csv, contains('body_site=back'));
  });

  test('caregiver summary honors toggles', () {
    final text = buildCaregiverSummary(
      spanish: false,
      includeSymptoms: true,
      includeSleep: false,
      includeEnergy: false,
      includeFlares: false,
      symptoms: [sym('Fatigue', 3, now)],
      sleep: const [],
      energy: const [],
      flares: const [],
      now: now,
    );
    expect(text, contains('Fatigue: 1'));
    expect(text, isNot(contains('Average sleep')));
    expect(text, contains('Not medical advice'));
  });

  test('health import parses JSON and CSV, rejects junk', () {
    final json = parseHealthImport(
      '[{"kind":"sleep","start":"2026-12-15T23:00:00","end":"2026-12-16T06:00:00"},'
      '{"kind":"heart_rate","start":"2026-12-16T08:00:00","value":72}]',
    );
    expect(json.length, 2);
    expect(json.first.kind, 'sleep');
    final csv = parseHealthImport(
      'timestamp,kind,value\n2026-12-16T08:00:00,steps,1200',
    );
    expect(csv.single.value, 1200);
    expect(parseHealthImport('not data'), isEmpty);
  });

  test('Zara visit prep + what changed show n, no dosing', () {
    const zara = ZaraAssistant(spanish: false);
    final symptoms = [
      for (var i = 0; i < 5; i++)
        sym('Fatigue', 3, now.subtract(Duration(days: i))),
    ];
    final prep = zara.visitPrep(
      symptoms: symptoms,
      sleep: const [],
      flares: const [],
      now: now,
    );
    expect(prep, contains('Fatigue: 5×'));
    final changed = zara.whatChanged(symptoms: symptoms, now: now);
    expect(changed.first, contains('Logged 5 of 14 days'));
    final unknown = zara.answer(
      'what dose should I take?',
      symptoms: symptoms,
      sleep: const [],
      flares: const [],
      weather: const [],
      now: now,
    );
    expect(unknown, contains('do not diagnose or suggest doses'));
  });

  test('Zara Spanish answers in Spanish', () {
    const zara = ZaraAssistant(spanish: true);
    final prep = zara.visitPrep(
      symptoms: const [],
      sleep: const [],
      flares: const [],
      now: now,
    );
    expect(prep, contains('Preparación de visita'));
  });

  test('weather correlation needs paired days', () {
    expect(
      weatherCorrelation(weather: const [], symptoms: const []),
      isNull,
    );
  });

  test('voice body site extraction EN/ES', () {
    expect(extractBodySite('my back pain is bad'), 'back');
    expect(extractBodySite('me duele la cabeza'), 'head');
    expect(extractBodySite('feeling tired'), '');
  });

  test('flare detail fields survive copyWith', () {
    final f = FlareEpisode(
      id: 'f1',
      packId: 'general',
      startedAt: now,
      status: FlareEpisode.kStatusConfirmed,
      origin: FlareEpisode.kOriginUser,
      createdAt: now,
      updatedAt: now,
      severity: 4,
      triggers: 'heat',
      whatHelped: 'rest',
    );
    final ended = f.copyWith(endedAt: now);
    expect(ended.severity, 4);
    expect(ended.whatHelped, 'rest');
  });
}
