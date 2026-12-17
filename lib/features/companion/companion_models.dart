/// v34 companion layer models + pure logic (2026-12-16).
///
/// Sleep, custom trackers, spoon/energy budget, weather, the
/// transparent Today glance, free CSV export, caregiver
/// summary, Health Connect import parsing, weather/symptom
/// correlation, and Zara — the local-first in-app assistant.
///
/// Zara is deliberately NOT a cloud chatbot and NOT medical
/// advice: it is deterministic on-device summarization over
/// the user's own logs (counts, spans, co-occurrence), visit
/// preparation, and plain-language pattern notes with the
/// evidence shown. No dosing, no diagnosis, no treatment
/// recommendations, no credits, no health data leaves the
/// phone. That is the Carey counter-position: same job
/// (prepare, summarize, notice), opposite trust model.
library;

import 'dart:convert';

import '../../core/models/episode.dart';
import '../../core/models/log_entries.dart';

class SleepEntry {
  const SleepEntry({
    required this.id,
    required this.startedAt,
    required this.endedAt,
    this.quality = 3,
    this.notes = '',
  });
  final String id;
  final DateTime startedAt;
  final DateTime endedAt;

  /// 0-5, user-picked.
  final int quality;
  final String notes;

  Duration get duration => endedAt.difference(startedAt);
  double get hours => duration.inMinutes / 60.0;

  Map<String, dynamic> toJson() => {
    'id': id,
    'startedAt': startedAt.toUtc().toIso8601String(),
    'endedAt': endedAt.toUtc().toIso8601String(),
    'quality': quality,
    'notes': notes,
  };
  factory SleepEntry.fromJson(Map<String, dynamic> j) => SleepEntry(
    id: j['id'] as String,
    startedAt: DateTime.parse(j['startedAt'] as String),
    endedAt: DateTime.parse(j['endedAt'] as String),
    quality: (j['quality'] as int?) ?? 3,
    notes: (j['notes'] as String?) ?? '',
  );
}

class CustomTracker {
  const CustomTracker({
    required this.id,
    required this.name,
    this.unit = '',
    this.maxValue = 10,
    required this.createdAt,
  });
  final String id;
  final String name;
  final String unit;
  final double maxValue;
  final DateTime createdAt;
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'unit': unit,
    'maxValue': maxValue,
    'createdAt': createdAt.toUtc().toIso8601String(),
  };
  factory CustomTracker.fromJson(Map<String, dynamic> j) => CustomTracker(
    id: j['id'] as String,
    name: j['name'] as String,
    unit: (j['unit'] as String?) ?? '',
    maxValue: (j['maxValue'] as num?)?.toDouble() ?? 10,
    createdAt: DateTime.parse(j['createdAt'] as String),
  );
}

class CustomTrackerLog {
  const CustomTrackerLog({
    required this.id,
    required this.trackerId,
    required this.trackerName,
    required this.timestamp,
    required this.value,
    this.notes = '',
  });
  final String id;
  final String trackerId;
  final String trackerName;
  final DateTime timestamp;
  final double value;
  final String notes;
  Map<String, dynamic> toJson() => {
    'id': id,
    'trackerId': trackerId,
    'trackerName': trackerName,
    'timestamp': timestamp.toUtc().toIso8601String(),
    'value': value,
    'notes': notes,
  };
  factory CustomTrackerLog.fromJson(Map<String, dynamic> j) => CustomTrackerLog(
    id: j['id'] as String,
    trackerId: j['trackerId'] as String,
    trackerName: (j['trackerName'] as String?) ?? '',
    timestamp: DateTime.parse(j['timestamp'] as String),
    value: (j['value'] as num).toDouble(),
    notes: (j['notes'] as String?) ?? '',
  );
}

class EnergyEntry {
  const EnergyEntry({
    required this.id,
    required this.timestamp,
    required this.activity,
    required this.spoons,
    this.notes = '',
  });
  final String id;
  final DateTime timestamp;
  final String activity;
  final double spoons;
  final String notes;
  Map<String, dynamic> toJson() => {
    'id': id,
    'timestamp': timestamp.toUtc().toIso8601String(),
    'activity': activity,
    'spoons': spoons,
    'notes': notes,
  };
  factory EnergyEntry.fromJson(Map<String, dynamic> j) => EnergyEntry(
    id: j['id'] as String,
    timestamp: DateTime.parse(j['timestamp'] as String),
    activity: j['activity'] as String,
    spoons: (j['spoons'] as num).toDouble(),
    notes: (j['notes'] as String?) ?? '',
  );
}

class WeatherEntry {
  const WeatherEntry({
    required this.id,
    required this.timestamp,
    this.temperatureC,
    this.pressureHpa,
    this.humidityPct,
    this.condition = '',
    this.source = 'manual',
  });
  final String id;
  final DateTime timestamp;
  final double? temperatureC;
  final double? pressureHpa;
  final double? humidityPct;
  final String condition;
  final String source;
  Map<String, dynamic> toJson() => {
    'id': id,
    'timestamp': timestamp.toUtc().toIso8601String(),
    'temperatureC': temperatureC,
    'pressureHpa': pressureHpa,
    'humidityPct': humidityPct,
    'condition': condition,
    'source': source,
  };
  factory WeatherEntry.fromJson(Map<String, dynamic> j) => WeatherEntry(
    id: j['id'] as String,
    timestamp: DateTime.parse(j['timestamp'] as String),
    temperatureC: (j['temperatureC'] as num?)?.toDouble(),
    pressureHpa: (j['pressureHpa'] as num?)?.toDouble(),
    humidityPct: (j['humidityPct'] as num?)?.toDouble(),
    condition: (j['condition'] as String?) ?? '',
    source: (j['source'] as String?) ?? 'manual',
  );
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Transparent Today glance: every input shown, no opaque
/// score. [spoonsLeft] may go negative — that is the crash
/// flag, stated plainly instead of hidden in a grade.
class TodayGlance {
  const TodayGlance({
    required this.sleepHours,
    required this.spoonBudget,
    required this.spoonsUsed,
    required this.symptomsToday,
    required this.worstSeverityToday,
    required this.flareOpen,
    required this.weather,
  });
  final double? sleepHours;
  final double spoonBudget;
  final double spoonsUsed;
  final int symptomsToday;
  final int? worstSeverityToday;
  final bool flareOpen;
  final WeatherEntry? weather;
  double get spoonsLeft => spoonBudget - spoonsUsed;
  bool get overBudget => spoonsLeft < 0;
}

TodayGlance computeTodayGlance({
  required DateTime now,
  required List<SleepEntry> sleep,
  required List<EnergyEntry> energy,
  required double spoonBudget,
  required List<SymptomEntry> symptoms,
  required List<FlareEpisode> flares,
  required List<WeatherEntry> weather,
}) {
  final lastSleep = sleep.where((s) => !s.endedAt.isAfter(now)).toList()
    ..sort((a, b) => b.endedAt.compareTo(a.endedAt));
  final todaySymptoms = symptoms
      .where((s) => _sameDay(s.timestamp, now) && s.severity > 0)
      .toList();
  final todayWeather = weather.where((w) => _sameDay(w.timestamp, now)).toList()
    ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  return TodayGlance(
    sleepHours: lastSleep.isEmpty ? null : lastSleep.first.hours,
    spoonBudget: spoonBudget,
    spoonsUsed: energy
        .where((e) => _sameDay(e.timestamp, now))
        .fold(0.0, (sum, e) => sum + e.spoons),
    symptomsToday: todaySymptoms.length,
    worstSeverityToday: todaySymptoms.isEmpty
        ? null
        : todaySymptoms.map((s) => s.severity).reduce((a, b) => a > b ? a : b),
    flareOpen: flares.any(
      (f) => f.status == FlareEpisode.kStatusConfirmed && f.endedAt == null,
    ),
    weather: todayWeather.isEmpty ? null : todayWeather.first,
  );
}

/// Pressure-change correlation, stated as counts with the
/// sample size — never as a medical claim. Returns null
/// until there are at least [minDays] paired days.
class WeatherCorrelation {
  const WeatherCorrelation({
    required this.pairedDays,
    required this.avgSeverityPressureFalling,
    required this.avgSeverityPressureSteady,
  });
  final int pairedDays;
  final double avgSeverityPressureFalling;
  final double avgSeverityPressureSteady;
}

WeatherCorrelation? weatherCorrelation({
  required List<WeatherEntry> weather,
  required List<SymptomEntry> symptoms,
  int minDays = 6,
}) {
  final byDay = <String, WeatherEntry>{};
  for (final w in weather) {
    if (w.pressureHpa == null) continue;
    byDay['${w.timestamp.year}-${w.timestamp.month}-${w.timestamp.day}'] = w;
  }
  final days = byDay.values.toList()
    ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
  var fallingSum = 0.0, steadySum = 0.0;
  var fallingDays = 0, steadyDays = 0;
  for (var i = 1; i < days.length; i++) {
    final delta = days[i].pressureHpa! - days[i - 1].pressureHpa!;
    final daySymptoms = symptoms.where(
      (s) => _sameDay(s.timestamp, days[i].timestamp) && s.severity > 0,
    );
    if (daySymptoms.isEmpty) continue;
    final avg =
        daySymptoms.fold(0, (sum, s) => sum + s.severity) / daySymptoms.length;
    if (delta <= -3) {
      fallingSum += avg;
      fallingDays++;
    } else {
      steadySum += avg;
      steadyDays++;
    }
  }
  if (fallingDays + steadyDays < minDays ||
      fallingDays == 0 ||
      steadyDays == 0) {
    return null;
  }
  return WeatherCorrelation(
    pairedDays: fallingDays + steadyDays,
    avgSeverityPressureFalling: fallingSum / fallingDays,
    avgSeverityPressureSteady: steadySum / steadyDays,
  );
}

String _csv(String f) =>
    (f.contains(',') || f.contains('"') || f.contains('\n'))
    ? '"${f.replaceAll('"', '""')}"'
    : f;

/// Free, always-available CSV of the user's own logs —
/// edit/delete/export are never paywalled (v34 rule).
String buildLogsCsv({
  required List<SymptomEntry> symptoms,
  required List<SleepEntry> sleep,
  required List<EnergyEntry> energy,
  required List<WeatherEntry> weather,
  required List<CustomTrackerLog> customLogs,
  required List<FlareEpisode> flares,
}) {
  final rows = <List<String>>[
    ['timestamp', 'kind', 'name', 'value', 'detail', 'notes'],
  ];
  for (final s in symptoms) {
    rows.add([
      s.timestamp.toIso8601String(),
      'symptom',
      s.symptom,
      '${s.severity}',
      [
        if (s.bodySite.isNotEmpty) 'body_site=${s.bodySite}',
        if (s.startedAt != null) 'started=${s.startedAt!.toIso8601String()}',
        if (s.endedAt != null) 'ended=${s.endedAt!.toIso8601String()}',
      ].join(';'),
      s.notes,
    ]);
  }
  for (final s in sleep) {
    rows.add([
      s.endedAt.toIso8601String(),
      'sleep',
      'sleep',
      s.hours.toStringAsFixed(2),
      'quality=${s.quality};started=${s.startedAt.toIso8601String()}',
      s.notes,
    ]);
  }
  for (final e in energy) {
    rows.add([
      e.timestamp.toIso8601String(),
      'energy',
      e.activity,
      '${e.spoons}',
      'spoons',
      e.notes,
    ]);
  }
  for (final w in weather) {
    rows.add([
      w.timestamp.toIso8601String(),
      'weather',
      w.condition,
      '${w.pressureHpa ?? ''}',
      'temp_c=${w.temperatureC ?? ''};humidity=${w.humidityPct ?? ''};source=${w.source}',
      '',
    ]);
  }
  for (final c in customLogs) {
    rows.add([
      c.timestamp.toIso8601String(),
      'custom',
      c.trackerName,
      '${c.value}',
      '',
      c.notes,
    ]);
  }
  for (final f in flares) {
    rows.add([
      f.startedAt.toIso8601String(),
      'flare',
      f.status,
      '${f.severity ?? ''}',
      'ended=${f.endedAt?.toIso8601String() ?? ''};triggers=${f.triggers};helped=${f.whatHelped}',
      f.notes,
    ]);
  }
  rows.sort((a, b) => a.first.compareTo(b.first));
  // Header stays first after sort (ISO timestamps sort after 'timestamp').
  return rows.map((r) => r.map(_csv).join(',')).join('\n');
}

/// Caregiver summary: only the categories the user toggled
/// on, plain text for any share target. No account, no
/// server, no viewer wall.
String buildCaregiverSummary({
  required bool spanish,
  required bool includeSymptoms,
  required bool includeSleep,
  required bool includeEnergy,
  required bool includeFlares,
  required List<SymptomEntry> symptoms,
  required List<SleepEntry> sleep,
  required List<EnergyEntry> energy,
  required List<FlareEpisode> flares,
  required DateTime now,
}) {
  final since = now.subtract(const Duration(days: 7));
  final b = StringBuffer()
    ..writeln(
      spanish
          ? 'Resumen Zebra Guardian — últimos 7 días'
          : 'Zebra Guardian summary — last 7 days',
    );
  if (includeSymptoms) {
    final recent = symptoms
        .where((s) => s.timestamp.isAfter(since) && s.severity > 0)
        .toList();
    b.writeln(
      spanish
          ? 'Síntomas registrados: ${recent.length}'
          : 'Symptoms logged: ${recent.length}',
    );
    final counts = <String, int>{};
    for (final s in recent) {
      counts[s.symptom] = (counts[s.symptom] ?? 0) + 1;
    }
    final top = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    for (final e in top.take(5)) {
      b.writeln('  ${e.key}: ${e.value}');
    }
  }
  if (includeSleep) {
    final recent = sleep.where((s) => s.endedAt.isAfter(since)).toList();
    if (recent.isNotEmpty) {
      final avg = recent.fold(0.0, (sum, s) => sum + s.hours) / recent.length;
      b.writeln(
        spanish
            ? 'Sueño promedio: ${avg.toStringAsFixed(1)} h (${recent.length} noches)'
            : 'Average sleep: ${avg.toStringAsFixed(1)} h (${recent.length} nights)',
      );
    }
  }
  if (includeEnergy) {
    final used = energy
        .where((e) => e.timestamp.isAfter(since))
        .fold(0.0, (sum, e) => sum + e.spoons);
    b.writeln(
      spanish
          ? 'Cucharas usadas (7 días): ${used.toStringAsFixed(0)}'
          : 'Spoons used (7 days): ${used.toStringAsFixed(0)}',
    );
  }
  if (includeFlares) {
    final open = flares.where(
      (f) => f.status == FlareEpisode.kStatusConfirmed && f.endedAt == null,
    );
    b.writeln(
      spanish
          ? 'Brote activo ahora: ${open.isEmpty ? 'no' : 'sí'}'
          : 'Flare open now: ${open.isEmpty ? 'no' : 'yes'}',
    );
  }
  b.writeln(
    spanish
        ? 'Compartido por la persona desde su propio registro. No es consejo médico.'
        : 'Shared by the person from their own log. Not medical advice.',
  );
  return b.toString();
}

/// Health Connect / wearable import parser (v34): accepts
/// the JSON shapes Health Connect exporters and common
/// wearable exports produce, plus simple CSV
/// (timestamp,kind,value). Parsed rows are returned for
/// user confirmation — the parser never writes storage.
/// Native Health Connect sync needs the platform plugin and
/// Play health permissions; this import path works today
/// with any export file, offline.
class HealthImportRow {
  const HealthImportRow({
    required this.kind,
    required this.start,
    this.end,
    required this.value,
  });

  /// 'sleep' | 'heart_rate' | 'steps' | 'weight'
  final String kind;
  final DateTime start;
  final DateTime? end;
  final double value;
}

List<HealthImportRow> parseHealthImport(String text) {
  final rows = <HealthImportRow>[];
  final trimmed = text.trim();
  if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
    try {
      final decoded = jsonDecode(trimmed);
      final list = decoded is List
          ? decoded
          : (decoded as Map)['records'] as List? ?? const [];
      for (final raw in list) {
        if (raw is! Map) continue;
        final kind = '${raw['kind'] ?? raw['type'] ?? ''}'.toLowerCase();
        final startRaw = raw['start'] ?? raw['startTime'] ?? raw['timestamp'];
        if (startRaw == null) continue;
        final start = DateTime.tryParse('$startRaw');
        if (start == null) continue;
        final endRaw = raw['end'] ?? raw['endTime'];
        final value = (raw['value'] as num?)?.toDouble() ?? 0;
        rows.add(
          HealthImportRow(
            kind: kind.contains('sleep')
                ? 'sleep'
                : kind.contains('heart')
                ? 'heart_rate'
                : kind.contains('step')
                ? 'steps'
                : kind.contains('weight')
                ? 'weight'
                : kind,
            start: start,
            end: endRaw == null ? null : DateTime.tryParse('$endRaw'),
            value: value,
          ),
        );
      }
      return rows;
    } catch (_) {
      return const [];
    }
  }
  for (final line in trimmed.split('\n').skip(1)) {
    final parts = line.split(',');
    if (parts.length < 3) continue;
    final start = DateTime.tryParse(parts[0].trim());
    final value = double.tryParse(parts[2].trim());
    if (start == null || value == null) continue;
    rows.add(
      HealthImportRow(
        kind: parts[1].trim().toLowerCase(),
        start: start,
        value: value,
      ),
    );
  }
  return rows;
}

/// Zara, the on-device assistant. Deterministic summaries
/// over the user's own logs with evidence counts. Every
/// answer ends with the not-medical-advice line in the UI.
class ZaraAssistant {
  const ZaraAssistant({required this.spanish});
  final bool spanish;

  String _t(String en, String es) => spanish ? es : en;

  /// "Prepare my visit": top symptoms, sleep, flares,
  /// questions to ask — from the last [days] days.
  String visitPrep({
    required List<SymptomEntry> symptoms,
    required List<SleepEntry> sleep,
    required List<FlareEpisode> flares,
    required DateTime now,
    int days = 30,
  }) {
    final since = now.subtract(Duration(days: days));
    final recent = symptoms
        .where((s) => s.timestamp.isAfter(since) && s.severity > 0)
        .toList();
    final counts = <String, List<int>>{};
    for (final s in recent) {
      counts.putIfAbsent(s.symptom, () => []).add(s.severity);
    }
    final top = counts.entries.toList()
      ..sort((a, b) => b.value.length.compareTo(a.value.length));
    final b = StringBuffer()
      ..writeln(
        _t(
          'Visit prep — last $days days, from your own log:',
          'Preparación de visita — últimos $days días, de tu registro:',
        ),
      );
    if (top.isEmpty) {
      b.writeln(
        _t(
          'No symptoms logged in this window yet.',
          'Aún no hay síntomas registrados en este período.',
        ),
      );
    }
    for (final e in top.take(5)) {
      final avg = e.value.fold(0, (a, c) => a + c) / e.value.length;
      b.writeln(
        '• ${e.key}: ${e.value.length}×, '
        '${_t('avg severity', 'gravedad media')} ${avg.toStringAsFixed(1)}/5',
      );
    }
    final recentSleep = sleep.where((s) => s.endedAt.isAfter(since)).toList();
    if (recentSleep.isNotEmpty) {
      final avg =
          recentSleep.fold(0.0, (sum, s) => sum + s.hours) / recentSleep.length;
      b.writeln(
        '• ${_t('Sleep', 'Sueño')}: ${avg.toStringAsFixed(1)} h '
        '${_t('avg over', 'de media en')} ${recentSleep.length} '
        '${_t('nights', 'noches')}',
      );
    }
    final flareCount = flares
        .where(
          (f) =>
              f.status == FlareEpisode.kStatusConfirmed &&
              f.startedAt.isAfter(since),
        )
        .length;
    b.writeln('• ${_t('Flares', 'Brotes')}: $flareCount');
    b.writeln(
      _t(
        'Questions you could ask: What pattern do you see? '
            'What should I track next? When should I check in sooner?',
        'Preguntas posibles: ¿Qué patrón ve? '
            '¿Qué debería registrar ahora? ¿Cuándo debo volver antes?',
      ),
    );
    return b.toString();
  }

  /// "What changed" plain sentences (UI adapt: their best
  /// screen) — this period vs the one before, with logging
  /// completeness and n, never a bare percent.
  List<String> whatChanged({
    required List<SymptomEntry> symptoms,
    required DateTime now,
    int days = 14,
  }) {
    final lines = <String>[];
    final curStart = now.subtract(Duration(days: days));
    final prevStart = now.subtract(Duration(days: days * 2));
    int loggedDays(DateTime from, DateTime to) => symptoms
        .where((s) => !s.timestamp.isBefore(from) && !s.timestamp.isAfter(to))
        .map(
          (s) => '${s.timestamp.year}-${s.timestamp.month}-${s.timestamp.day}',
        )
        .toSet()
        .length;
    lines.add(
      _t(
        'Logged ${loggedDays(curStart, now)} of $days days '
            '(before: ${loggedDays(prevStart, curStart)} of $days).',
        'Registrados ${loggedDays(curStart, now)} de $days días '
            '(antes: ${loggedDays(prevStart, curStart)} de $days).',
      ),
    );
    final names = symptoms.map((s) => s.symptom).toSet();
    for (final name in names) {
      List<SymptomEntry> inWindow(DateTime from, DateTime to) => symptoms
          .where(
            (s) =>
                s.symptom == name &&
                s.severity > 0 &&
                !s.timestamp.isBefore(from) &&
                !s.timestamp.isAfter(to),
          )
          .toList();
      final cur = inWindow(curStart, now);
      final prev = inWindow(
        prevStart,
        curStart.subtract(const Duration(microseconds: 1)),
      );
      if (cur.isEmpty && prev.isEmpty) continue;
      double avg(List<SymptomEntry> l) =>
          l.isEmpty ? 0 : l.fold(0, (a, s) => a + s.severity) / l.length;
      lines.add(
        _t(
          '$name: ${prev.length}× → ${cur.length}×, severity '
              '${avg(prev).toStringAsFixed(1)} → ${avg(cur).toStringAsFixed(1)}/5.',
          '$name: ${prev.length}× → ${cur.length}×, gravedad '
              '${avg(prev).toStringAsFixed(1)} → ${avg(cur).toStringAsFixed(1)}/5.',
        ),
      );
    }
    return lines;
  }

  /// Suggested-question answer router: deterministic, shows
  /// the window it used. Unknown questions get an honest
  /// capability list instead of a fabricated answer.
  String answer(
    String question, {
    required List<SymptomEntry> symptoms,
    required List<SleepEntry> sleep,
    required List<FlareEpisode> flares,
    required List<WeatherEntry> weather,
    required DateTime now,
  }) {
    final q = question.toLowerCase();
    if (q.contains('visit') ||
        q.contains('doctor') ||
        q.contains('visita') ||
        q.contains('médico') ||
        q.contains('medico')) {
      return visitPrep(
        symptoms: symptoms,
        sleep: sleep,
        flares: flares,
        now: now,
      );
    }
    if (q.contains('changed') || q.contains('cambió') || q.contains('cambio')) {
      return whatChanged(symptoms: symptoms, now: now).join('\n');
    }
    if (q.contains('pattern') ||
        q.contains('sleep') ||
        q.contains('patrón') ||
        q.contains('patron') ||
        q.contains('sueño') ||
        q.contains('sueno') ||
        q.contains('weather') ||
        q.contains('clima')) {
      return patternNotes(
        symptoms: symptoms,
        sleep: sleep,
        weather: weather,
        now: now,
      ).join('\n');
    }
    return _t(
      'I answer from your own log on this phone: try '
          '"Prepare my visit", "What changed?", or "Any patterns?". '
          'I do not diagnose or suggest doses.',
      'Respondo desde tu registro en este teléfono: prueba '
          '"Prepara mi visita", "¿Qué cambió?" o "¿Algún patrón?". '
          'No diagnostico ni sugiero dosis.',
    );
  }

  /// Plain pattern notes with sample sizes. Co-occurrence
  /// only; correlation language stays honest.
  List<String> patternNotes({
    required List<SymptomEntry> symptoms,
    required List<SleepEntry> sleep,
    required List<WeatherEntry> weather,
    required DateTime now,
  }) {
    final notes = <String>[];
    // Short sleep -> next-day severity.
    var shortSum = 0.0, okSum = 0.0;
    var shortDays = 0, okDays = 0;
    for (final s in sleep) {
      final nextDay = s.endedAt.add(const Duration(hours: 12));
      final daySymptoms = symptoms.where(
        (x) => _sameDay(x.timestamp, nextDay) && x.severity > 0,
      );
      if (daySymptoms.isEmpty) continue;
      final avg =
          daySymptoms.fold(0, (sum, x) => sum + x.severity) /
          daySymptoms.length;
      if (s.hours < 6) {
        shortSum += avg;
        shortDays++;
      } else {
        okSum += avg;
        okDays++;
      }
    }
    if (shortDays >= 3 && okDays >= 3) {
      notes.add(
        _t(
          'After nights under 6 h, next-day severity averaged '
              '${(shortSum / shortDays).toStringAsFixed(1)}/5 '
              '($shortDays days) vs ${(okSum / okDays).toStringAsFixed(1)}/5 '
              'after longer nights ($okDays days).',
          'Tras noches de menos de 6 h, la gravedad del día siguiente '
              'promedió ${(shortSum / shortDays).toStringAsFixed(1)}/5 '
              '($shortDays días) frente a ${(okSum / okDays).toStringAsFixed(1)}/5 '
              'tras noches más largas ($okDays días).',
        ),
      );
    }
    final wc = weatherCorrelation(weather: weather, symptoms: symptoms);
    if (wc != null) {
      notes.add(
        _t(
          'On falling-pressure days severity averaged '
              '${wc.avgSeverityPressureFalling.toStringAsFixed(1)}/5 vs '
              '${wc.avgSeverityPressureSteady.toStringAsFixed(1)}/5 on steadier '
              'days (${wc.pairedDays} paired days).',
          'En días de presión en caída la gravedad promedió '
              '${wc.avgSeverityPressureFalling.toStringAsFixed(1)}/5 frente a '
              '${wc.avgSeverityPressureSteady.toStringAsFixed(1)}/5 en días '
              'estables (${wc.pairedDays} días emparejados).',
        ),
      );
    }
    if (notes.isEmpty) {
      notes.add(
        _t(
          'Not enough paired days yet for an honest pattern note. '
              'Sleep + symptom logs on the same days unlock this.',
          'Aún no hay suficientes días emparejados para una nota honesta. '
              'Registrar sueño y síntomas los mismos días lo desbloquea.',
        ),
      );
    }
    return notes;
  }
}

/// Monetization-ready scaffolding (plan §11, 2026-12-16):
/// free-core boundaries hard-coded, no public pricing copy.
/// Edit/delete/export/history/report/CSV are NEVER paywalled.
const List<String> kNeverPaywall = [
  'edit',
  'delete',
  'export',
  'history',
  'doctor_report',
  'csv',
  'logging',
  'voice',
];

/// Sponsored-access flag: dormant until a sponsor program
/// exists. When on, entitlement grants without payment and
/// the UI must say so plainly.
const bool kSponsoredAccessEnabled = false;

/// Privacy-safe funnel: aggregate local counters only, no
/// tracking SDKs, no network, disclosed in Privacy. Keys are
/// settings rows 'funnel_event'.
const List<String> kFunnelEvents = [
  'zara_ask',
  'csv_export',
  'caregiver_share',
  'referral_share',
  'sleep_log',
  'flare_start',
];

/// Condition-pack custom-tracker presets: one tap seeds the
/// trackers a pack commonly needs; user can delete any.
const Map<String, List<(String, String)>> kPackTrackerPresets = {
  'celiac': [('Gluten exposure', 'times'), ('Bloating', '/10')],
  'pots': [('Standing heart rate', 'bpm'), ('Dizziness', '/10')],
  'mcas': [('Reaction', '/10'), ('Histamine load', '/10')],
  'heds': [('Joint pain', '/10'), ('Subluxations', 'times')],
  'cvid': [('Infection symptoms', '/10'), ('Infusion day', 'yes/no')],
  'long_covid': [('Brain fog', '/10'), ('PEM crash', '/10')],
  'yao': [('Fever', 'C'), ('Rash', '/10')],
};

/// ---- v35: weather by device location (opt-in, coarse) ----

/// Round a coordinate to ~1 km (2 decimals) BEFORE it is sent
/// anywhere or cached. Precise location never leaves the
/// phone and no precise trail is stored.
double coarseCoordinate(double v) => (v * 100).round() / 100;

class CoarseLocation {
  const CoarseLocation(this.latitude, this.longitude);
  final double latitude;
  final double longitude;
  factory CoarseLocation.fromPrecise(double lat, double lon) =>
      CoarseLocation(coarseCoordinate(lat), coarseCoordinate(lon));
  String encode() => '$latitude,$longitude';
  static CoarseLocation? decode(String? raw) {
    if (raw == null) return null;
    final parts = raw.split(',');
    if (parts.length != 2) return null;
    final lat = double.tryParse(parts[0]);
    final lon = double.tryParse(parts[1]);
    if (lat == null || lon == null) return null;
    // Re-round on read: a cache written by anything else can
    // never resurrect precise coordinates.
    return CoarseLocation.fromPrecise(lat, lon);
  }
}

/// ---- v35: Eight Sleep connection (import route) ----
///
/// Honest connection model: Zebra Guardian does NOT ask for
/// or store an Eight Sleep password and has no Eight Sleep
/// account API key. The connection is the user's own export /
/// Health Connect sync from the Eight Sleep app, imported
/// on-device when the user taps. Status, last sync, imported
/// count, last error, and disconnect are all explicit.
class EightSleepStatus {
  const EightSleepStatus({
    this.connected = false,
    this.lastSyncAt,
    this.lastImportedCount = 0,
    this.lastError = '',
  });
  final bool connected;
  final DateTime? lastSyncAt;
  final int lastImportedCount;
  final String lastError;
}

class EightSleepSession {
  const EightSleepSession({
    required this.startedAt,
    required this.endedAt,
    this.quality = 3,
    this.heartRate,
  });
  final DateTime startedAt;
  final DateTime endedAt;
  final int quality;
  final int? heartRate;
  double get hours => endedAt.difference(startedAt).inMinutes / 60;
}

/// Parse Eight Sleep-shaped exports: a JSON list, or an
/// object with sessions/sleep/data, fields start/end or
/// bedtime/wakeup (ISO or epoch seconds), duration in
/// seconds/minutes when end is missing, score 0-100 mapped
/// to quality 0-5, optional heart rate. Junk yields [].
List<EightSleepSession> parseEightSleepImport(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return const [];
  Object? decoded;
  try {
    decoded = jsonDecode(trimmed);
  } catch (_) {
    return const [];
  }
  final List<dynamic> rawList;
  if (decoded is List) {
    rawList = decoded;
  } else if (decoded is Map) {
    final v = decoded['sessions'] ?? decoded['sleep'] ?? decoded['data'];
    if (v is! List) return const [];
    rawList = v;
  } else {
    return const [];
  }
  DateTime? parseTime(Object? v) {
    if (v == null) return null;
    if (v is num) {
      // Epoch seconds (or milliseconds when huge).
      final ms = v > 100000000000 ? v.toInt() : (v * 1000).toInt();
      return DateTime.fromMillisecondsSinceEpoch(ms);
    }
    return DateTime.tryParse('$v');
  }

  final out = <EightSleepSession>[];
  for (final raw in rawList) {
    if (raw is! Map) continue;
    final start = parseTime(
      raw['start'] ?? raw['startTime'] ?? raw['bedtime'] ?? raw['bedTime'],
    );
    if (start == null) continue;
    var end = parseTime(
      raw['end'] ?? raw['endTime'] ?? raw['wakeup'] ?? raw['wakeTime'],
    );
    if (end == null) {
      final durSec = (raw['durationSeconds'] as num?)?.toDouble();
      final durMin = (raw['durationMinutes'] as num?)?.toDouble();
      final dur = (raw['duration'] as num?)?.toDouble();
      final minutes = durMin ?? (durSec != null ? durSec / 60 : dur);
      if (minutes == null || minutes <= 0) continue;
      // Bare "duration" over 24h in minutes is really seconds.
      final mins = minutes > 1440 ? minutes / 60 : minutes;
      end = start.add(Duration(minutes: mins.round()));
    }
    if (!end.isAfter(start)) continue;
    final score = (raw['score'] as num?)?.toDouble();
    final quality = score == null ? 3 : (score / 20).round().clamp(0, 5);
    final hr = (raw['heartRate'] as num?) ?? (raw['hr'] as num?);
    out.add(
      EightSleepSession(
        startedAt: start,
        endedAt: end,
        quality: quality,
        heartRate: hr?.round(),
      ),
    );
  }
  out.sort((a, b) => b.endedAt.compareTo(a.endedAt));
  return out;
}

/// Sessions not already in the sleep log (same start+end
/// within 5 minutes), so re-importing never duplicates.
List<EightSleepSession> newEightSleepSessions(
  List<EightSleepSession> sessions,
  List<SleepEntry> existing,
) {
  bool dup(EightSleepSession s) => existing.any(
    (e) =>
        e.startedAt.difference(s.startedAt).inMinutes.abs() <= 5 &&
        e.endedAt.difference(s.endedAt).inMinutes.abs() <= 5,
  );
  return sessions.where((s) => !dup(s)).toList();
}

/// ---- v35: unified Connections (honest routes only) ----
///
/// Every source connects by the user's own export or Health
/// Connect sync, imported on-device on tap. No source here
/// claims live sync, and no password/token is asked for or
/// stored. When a real account API exists later, its route
/// text changes — until then this is the truth in the UI.
class ConnectionSource {
  const ConnectionSource({
    required this.id,
    required this.nameEn,
    required this.nameEs,
    required this.routeEn,
    required this.routeEs,
    required this.dataEn,
    required this.dataEs,
  });
  final String id;
  final String nameEn;
  final String nameEs;
  final String routeEn;
  final String routeEs;
  final String dataEn;
  final String dataEs;
}

const List<ConnectionSource> kConnectionSources = [
  ConnectionSource(
    id: 'eight_sleep',
    nameEn: 'Eight Sleep',
    nameEs: 'Eight Sleep',
    routeEn: 'Import below (export or Health Connect)',
    routeEs: 'Importación abajo (exportación o Health Connect)',
    dataEn: 'Sleep sessions, score, heart rate',
    dataEs: 'Sesiones de sueño, puntuación, ritmo cardíaco',
  ),
  ConnectionSource(
    id: 'wear_os',
    nameEn: 'Watch / Wear OS',
    nameEs: 'Reloj / Wear OS',
    routeEn: 'Via Health Connect export, then import here',
    routeEs: 'Por exportación de Health Connect, luego importar aquí',
    dataEn: 'Sleep, heart rate',
    dataEs: 'Sueño, ritmo cardíaco',
  ),
  ConnectionSource(
    id: 'health_connect',
    nameEn: 'Health Connect',
    nameEs: 'Health Connect',
    routeEn: 'Paste a Health Connect export (JSON/CSV)',
    routeEs: 'Pega una exportación de Health Connect (JSON/CSV)',
    dataEn: 'Sleep, heart rate',
    dataEs: 'Sueño, ritmo cardíaco',
  ),
  ConnectionSource(
    id: 'fitbit',
    nameEn: 'Fitbit',
    nameEs: 'Fitbit',
    routeEn: 'Sync Fitbit to Health Connect, export, import here',
    routeEs: 'Sincroniza Fitbit con Health Connect, exporta e importa',
    dataEn: 'Sleep, heart rate',
    dataEs: 'Sueño, ritmo cardíaco',
  ),
  ConnectionSource(
    id: 'garmin',
    nameEn: 'Garmin',
    nameEs: 'Garmin',
    routeEn: 'Sync Garmin to Health Connect, export, import here',
    routeEs: 'Sincroniza Garmin con Health Connect, exporta e importa',
    dataEn: 'Sleep, heart rate',
    dataEs: 'Sueño, ritmo cardíaco',
  ),
  ConnectionSource(
    id: 'oura',
    nameEn: 'Oura',
    nameEs: 'Oura',
    routeEn: 'Sync Oura to Health Connect, export, import here',
    routeEs: 'Sincroniza Oura con Health Connect, exporta e importa',
    dataEn: 'Sleep, heart rate',
    dataEs: 'Sueño, ritmo cardíaco',
  ),
  ConnectionSource(
    id: 'withings',
    nameEn: 'Withings',
    nameEs: 'Withings',
    routeEn: 'Sync Withings to Health Connect, export, import here',
    routeEs: 'Sincroniza Withings con Health Connect, exporta e importa',
    dataEn: 'Sleep, heart rate, weight (weight not yet imported)',
    dataEs: 'Sueño, ritmo cardíaco, peso (peso aún no se importa)',
  ),
];

class ConnectionStatus {
  const ConnectionStatus({
    this.connected = false,
    this.lastSyncAt,
    this.lastImportedCount = 0,
    this.lastError = '',
  });
  final bool connected;
  final DateTime? lastSyncAt;
  final int lastImportedCount;
  final String lastError;
}
