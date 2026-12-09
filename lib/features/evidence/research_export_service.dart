import '../../core/models/log_entries.dart';
import '../../core/patterns/pattern_detector.dart';

/// Research data package (BCBI readiness pass, 2026-11-03).
///
/// Clinicians read FHIR or the Doctor Report. Researchers compute on
/// tidy tables. This service produces the three artifacts an evaluation
/// team asks for after the FHIR bundle:
///
/// - a de-identified CSV, one row per logged record, with a stable
///   column set and no free-text notes (a has_notes flag only, so the
///   file is safe to share for methods review), and
/// - a data dictionary CSV defining every column, and
/// - a data quality report (Markdown) measuring coverage,
///   completeness, and adherence, the first questions asked about any
///   patient-generated dataset.
///
/// Everything is computed on-device from the same entries the FHIR
/// export uses, so the three views can never disagree about counts.
class ResearchExportService {
  const ResearchExportService();

  /// Column set for the research CSV. Stable: new columns append,
  /// existing ones never move, so downstream analysis code survives
  /// app updates.
  static const List<String> csvColumns = [
    'record_type',
    'timestamp_utc',
    'code',
    'value',
    'severity',
    'unit',
    'gluten_free',
    'ate_out',
    'status',
    'position',
    'has_notes',
  ];

  String _csvEscape(String field) {
    if (field.contains(',') || field.contains('"') || field.contains('\n')) {
      return '"${field.replaceAll('"', '""')}"';
    }
    return field;
  }

  String _row(List<String> fields) => fields.map(_csvEscape).join(',');

  /// Builds the tidy research CSV.
  String buildResearchCsv({
    required List<SymptomEntry> symptoms,
    required List<MealEntry> meals,
    required List<MedicationEntry> medications,
    List<VitalsEntry> vitals = const [],
  }) {
    final rows = <List<String>>[
      csvColumns,
    ];
    String ts(DateTime t) => t.toUtc().toIso8601String();
    String flag(bool b) => b ? 'true' : 'false';

    for (final s in symptoms) {
      rows.add([
        'symptom',
        ts(s.timestamp),
        'symptom-log',
        s.symptom,
        '${s.severity}',
        'score',
        '',
        '',
        '',
        '',
        flag(s.notes.isNotEmpty),
      ]);
    }
    for (final m in meals) {
      rows.add([
        'meal',
        ts(m.timestamp),
        'meal-log',
        m.foods.join('; '),
        '',
        '',
        flag(m.glutenFree),
        flag(m.ateOut),
        '',
        '',
        flag(m.notes.isNotEmpty),
      ]);
    }
    for (final med in medications) {
      rows.add([
        'medication',
        ts(med.timestamp),
        'medication',
        med.dose.isEmpty ? med.name : '${med.name} ${med.dose}',
        '',
        '',
        '',
        '',
        med.status,
        '',
        flag(med.notes.isNotEmpty),
      ]);
    }
    for (final v in vitals) {
      if (v.heartRate != null) {
        rows.add([
          'vitals',
          ts(v.timestamp),
          '8867-4',
          '${v.heartRate}',
          '',
          '/min',
          '',
          '',
          '',
          v.position,
          flag(v.notes.isNotEmpty),
        ]);
      }
      if (v.systolic != null && v.diastolic != null) {
        rows.add([
          'vitals',
          ts(v.timestamp),
          '85354-9',
          '${v.systolic}/${v.diastolic}',
          '',
          'mm[Hg]',
          '',
          '',
          '',
          v.position,
          flag(v.notes.isNotEmpty),
        ]);
      }
    }
    return rows.map(_row).join('\n');
  }

  /// The data dictionary for [buildResearchCsv] plus the FHIR code
  /// systems, as CSV so it can be attached to a study protocol as-is.
  String buildDataDictionaryCsv() {
    final rows = <List<String>>[
      ['field', 'applies_to', 'type', 'code_system', 'description'],
      ['record_type', 'all rows', 'string', '', 'symptom, meal, medication, or vitals'],
      ['timestamp_utc', 'all rows', 'datetime (ISO 8601, UTC)', '', 'When the event was logged as happening'],
      ['code', 'all rows', 'string', 'zebraguardian.app patient-log, or LOINC for vitals', 'symptom-log, meal-log, medication, 8867-4 (heart rate), 85354-9 (blood pressure panel)'],
      ['value', 'all rows', 'string', '', 'Symptom name, meal foods, medication name and dose, or vital value'],
      ['severity', 'symptom', 'integer 0-5', '', 'User-rated severity; 3 or higher counts as a significant episode'],
      ['unit', 'vitals', 'string', 'UCUM', '/min for heart rate, mm[Hg] for blood pressure'],
      ['gluten_free', 'meal', 'boolean', '', 'Whether the meal was marked gluten-free by the user'],
      ['ate_out', 'meal', 'boolean', '', 'Whether the meal was eaten out (restaurant or takeaway)'],
      ['status', 'medication', 'string', '', 'taken or skipped, as logged'],
      ['position', 'vitals', 'string', '', 'Body position when measured: Lying, Sitting, or Standing'],
      ['has_notes', 'all rows', 'boolean', '', 'Whether the user attached a free-text note. Note text is never included in research exports.'],
    ];
    return rows.map(_row).join('\n');
  }

  /// A Markdown data quality report over the same entries the exports
  /// are built from. [fhirResourceCounts] comes from the generated
  /// bundle, so the report and the bundle are guaranteed consistent.
  String buildDataQualityReport({
    required List<SymptomEntry> symptoms,
    required List<MealEntry> meals,
    required List<MedicationEntry> medications,
    List<VitalsEntry> vitals = const [],
    int findingsCount = 0,
    Map<String, int> fhirResourceCounts = const {},
    required DateTime generatedAt,
    bool demoData = false,
  }) {
    final allTimes = <DateTime>[
      for (final e in symptoms) e.timestamp,
      for (final e in meals) e.timestamp,
      for (final e in medications) e.timestamp,
      for (final e in vitals) e.timestamp,
    ]..sort();
    final total = symptoms.length + meals.length + medications.length + vitals.length;

    final b = StringBuffer();
    b.writeln('# Zebra Guardian: Data Quality Report');
    b.writeln();
    b.writeln('Generated ${generatedAt.toUtc().toIso8601String()} on-device. '
        'De-identified: no names, no free-text notes.');
    b.writeln();
    if (demoData) {
      b.writeln('DEMO DATA: built from the modeled demo dataset, '
          'not a real patient log.');
      b.writeln();
    }
    if (allTimes.isEmpty) {
      b.writeln('No records logged yet, so there is nothing to measure.');
      return b.toString();
    }

    final firstDay = DateTime.utc(
        allTimes.first.year, allTimes.first.month, allTimes.first.day);
    final lastDay =
        DateTime.utc(allTimes.last.year, allTimes.last.month, allTimes.last.day);
    final spanDays = lastDay.difference(firstDay).inDays + 1;
    final activeDays = allTimes
        .map((t) => DateTime.utc(t.year, t.month, t.day))
        .toSet()
        .length;

    b.writeln('## Coverage');
    b.writeln();
    b.writeln('- Records: $total total '
        '(${symptoms.length} symptoms, ${meals.length} meals, '
        '${medications.length} medications, ${vitals.length} vitals)');
    b.writeln('- Period: ${firstDay.toIso8601String().substring(0, 10)} to '
        '${lastDay.toIso8601String().substring(0, 10)} ($spanDays days)');
    b.writeln('- Active logging days: $activeDays of $spanDays '
        '(${_pct(activeDays, spanDays)})');
    b.writeln('- Records per active day: '
        '${(total / activeDays).toStringAsFixed(1)}');
    b.writeln('- Candidate pattern findings: $findingsCount');
    b.writeln();

    b.writeln('## Symptoms');
    b.writeln();
    if (symptoms.isEmpty) {
      b.writeln('- None logged.');
    } else {
      final significant =
          symptoms.where((s) => s.severity >= PatternDetector.minSeverity).length;
      b.writeln('- Significant episodes (severity 3+): $significant of '
          '${symptoms.length} (${_pct(significant, symptoms.length)})');
      final dist = <int, int>{};
      for (final s in symptoms) {
        dist[s.severity] = (dist[s.severity] ?? 0) + 1;
      }
      final parts = [
        for (var sev = 0; sev <= 5; sev++)
          if (dist.containsKey(sev)) 'severity $sev: ${dist[sev]}',
      ];
      b.writeln('- Distribution: ${parts.join(', ')}');
      final withNotes = symptoms.where((s) => s.notes.isNotEmpty).length;
      b.writeln('- With notes attached: $withNotes '
          '(${_pct(withNotes, symptoms.length)})');
    }
    b.writeln();

    b.writeln('## Meals');
    b.writeln();
    if (meals.isEmpty) {
      b.writeln('- None logged.');
    } else {
      final gf = meals.where((m) => m.glutenFree).length;
      final out = meals.where((m) => m.ateOut).length;
      b.writeln('- Marked gluten-free: $gf of ${meals.length} '
          '(${_pct(gf, meals.length)})');
      b.writeln('- Eaten out: $out (${_pct(out, meals.length)})');
    }
    b.writeln();

    b.writeln('## Medications');
    b.writeln();
    if (medications.isEmpty) {
      b.writeln('- None logged.');
    } else {
      final taken = medications.where((m) => m.status != 'skipped').length;
      final skipped = medications.length - taken;
      b.writeln('- Taken: $taken, skipped: $skipped '
          '(logged adherence ${_pct(taken, medications.length)})');
    }
    b.writeln();

    b.writeln('## Vitals');
    b.writeln();
    if (vitals.isEmpty) {
      b.writeln('- None logged.');
    } else {
      final withHr = vitals.where((v) => v.heartRate != null).length;
      final withBp =
          vitals.where((v) => v.systolic != null && v.diastolic != null).length;
      b.writeln('- Readings: ${vitals.length}; with heart rate: $withHr '
          '(${_pct(withHr, vitals.length)}); with full blood pressure: '
          '$withBp (${_pct(withBp, vitals.length)})');
      final positions = <String, int>{};
      for (final v in vitals) {
        positions[v.position] = (positions[v.position] ?? 0) + 1;
      }
      final parts = [
        for (final e in positions.entries) '${e.key}: ${e.value}',
      ];
      b.writeln('- Positions: ${parts.join(', ')}');
    }
    b.writeln();

    if (fhirResourceCounts.isNotEmpty) {
      b.writeln('## FHIR export composition');
      b.writeln();
      final keys = fhirResourceCounts.keys.toList()..sort();
      for (final k in keys) {
        b.writeln('- $k: ${fhirResourceCounts[k]}');
      }
      b.writeln();
    }
    b.writeln('Counts here are computed from the same on-device records '
        'as the FHIR bundle and research CSV, so the three views agree.');
    return b.toString();
  }

  String _pct(int part, int whole) =>
      whole == 0 ? '0%' : '${(part / whole * 100).toStringAsFixed(0)}%';
}
