/// v34 companion page (2026-12-16): Zara on-device assistant,
/// check-in card grid, sleep, spoons, flare, weather, custom
/// trackers, med snooze, free CSV, caregiver share, referral,
/// Health Connect import. EN/ES parity via [_t]; stored
/// values stay canonical. No pricing, no paywall on
/// edit/delete/export, no medical advice or dosing.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/database/log_repository.dart';
import '../../core/ids.dart';
import '../../core/models/episode.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../../theme/zebra_mascot.dart';
import '../medications/medication_schedule.dart';
import '../voice/voice_text_field.dart';
import 'companion_models.dart';

class CompanionPage extends StatefulWidget {
  const CompanionPage({super.key, required this.repository});
  final LogRepository repository;

  @override
  State<CompanionPage> createState() => _CompanionPageState();
}

class _CompanionPageState extends State<CompanionPage> {
  bool get _es => context.appLanguage == AppLanguage.spanish;
  String _t(String en, String es) => _es ? es : en;

  bool _loading = true;
  List<SleepEntry> _sleep = const [];
  List<EnergyEntry> _energy = const [];
  List<WeatherEntry> _weather = const [];
  List<CustomTracker> _trackers = const [];
  List<CustomTrackerLog> _customLogs = const [];
  List<FlareEpisode> _flares = const [];
  double _spoonBudget = 12;
  String _packId = 'general';
  String? _zaraAnswer;
  final _question = TextEditingController();
  final _activity = TextEditingController();
  final _place = TextEditingController();
  final _trackerName = TextEditingController();
  final _trackerUnit = TextEditingController();
  final _importText = TextEditingController();
  double _spoons = 2;
  double _sleepHours = 7;
  int _sleepQuality = 3;
  int _flareSeverity = 3;
  final _flareTriggers = TextEditingController();
  final _flareHelped = TextEditingController();
  bool _shareSymptoms = true;
  bool _shareSleep = true;
  bool _shareEnergy = true;
  bool _shareFlares = true;
  List<DueDose> _due = const [];
  Map<String, String> _snoozes = const {};

  LogRepository get _repo => widget.repository;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in [
      _question,
      _activity,
      _place,
      _trackerName,
      _trackerUnit,
      _importText,
      _flareTriggers,
      _flareHelped,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final c = _repo.companionRepository;
    final profile = await _repo.profile();
    final budget = await _repo.getSetting('spoon_budget');
    final today = await _repo.watchTodayData().first;
    final snoozes = <String, String>{};
    for (final d in today.dueDoses) {
      final v = await _repo.getSetting(_snoozeKey(d));
      if (v != null) snoozes[_snoozeKey(d)] = v;
    }
    final sleep = await c.sleepEntries();
    final energy = await c.energyEntries();
    final weather = await c.weatherEntries();
    final trackers = await c.trackers();
    final customLogs = await c.customLogs();
    // All packs' flares: companion is condition-agnostic.
    final flares = <FlareEpisode>[
      ...await _repo.episodeRepository.episodes(packId: profile.packId),
      if (profile.packId != 'yao')
        ...await _repo.episodeRepository.episodes(packId: 'yao'),
      if (profile.packId != 'general')
        ...await _repo.episodeRepository.episodes(packId: 'general'),
    ];
    if (!mounted) return;
    setState(() {
      _sleep = sleep;
      _energy = energy;
      _weather = weather;
      _trackers = trackers;
      _customLogs = customLogs;
      _flares = flares;
      _packId = profile.packId;
      _spoonBudget = double.tryParse(budget ?? '') ?? 12;
      _due = today.dueDoses;
      _snoozes = snoozes;
      _loading = false;
    });
  }

  String _snoozeKey(DueDose d) =>
      'med_snooze_${d.schedule.id}_${d.scheduledAt.toIso8601String()}';

  void _snack(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _askZara(String q) async {
    await _funnel('zara_ask');
    final symptoms = await _repo.symptoms();
    if (!mounted) return;
    setState(() {
      _zaraAnswer = ZaraAssistant(spanish: _es).answer(
        q,
        symptoms: symptoms,
        sleep: _sleep,
        flares: _flares,
        weather: _weather,
        now: DateTime.now(),
      );
    });
  }

  String _ago(DateTime at) {
    final d = DateTime.now().difference(at);
    if (d.inMinutes < 60) return '${d.inMinutes}m';
    if (d.inHours < 24) return '${d.inHours}h';
    return '${d.inDays}d';
  }

  Widget _section(String title, IconData icon, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _checkInGrid() {
    final now = DateTime.now();
    final glanceSleep = _sleep.isEmpty ? null : _sleep.first;
    final usedToday = _energy
        .where(
          (e) =>
              e.timestamp.year == now.year &&
              e.timestamp.month == now.month &&
              e.timestamp.day == now.day,
        )
        .fold(0.0, (a, e) => a + e.spoons);
    final openFlare = _flares.any(
      (f) => f.status == FlareEpisode.kStatusConfirmed && f.endedAt == null,
    );
    final cards = <(IconData, String, String, bool)>[
      (
        Icons.bedtime,
        _t('Sleep', 'Sueño'),
        glanceSleep == null
            ? _t('Not logged', 'Sin registrar')
            : '${glanceSleep.hours.toStringAsFixed(1)} h · ${_ago(glanceSleep.endedAt)}',
        glanceSleep != null && now.difference(glanceSleep.endedAt).inHours < 24,
      ),
      (
        Icons.battery_charging_full,
        _t('Spoons', 'Cucharas'),
        '${(_spoonBudget - usedToday).toStringAsFixed(0)} ${_t('left of', 'de')} ${_spoonBudget.toStringAsFixed(0)}',
        usedToday > 0,
      ),
      (
        Icons.local_fire_department,
        _t('Flare', 'Brote'),
        openFlare ? _t('Open now', 'Activo ahora') : _t('None open', 'Ninguno'),
        openFlare,
      ),
      (
        Icons.cloud,
        _t('Weather', 'Clima'),
        _weather.isEmpty
            ? _t('Not logged', 'Sin registrar')
            : '${_weather.first.pressureHpa?.toStringAsFixed(0) ?? '—'} hPa · ${_ago(_weather.first.timestamp)}',
        _weather.isNotEmpty &&
            now.difference(_weather.first.timestamp).inHours < 24,
      ),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.6,
      children: [
        for (final (icon, title, detail, done) in cards)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Icon(icon),
                      const SizedBox(width: 6),
                      Expanded(child: Text(title)),
                      Icon(
                        done ? Icons.check_circle : Icons.add_circle_outline,
                        size: 20,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(detail),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _fetchWeather() async {
    final place = _place.text.trim();
    if (place.isEmpty) return;
    try {
      final geo = await http.get(
        Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
          'name': place,
          'count': '1',
        }),
      );
      final results =
          (jsonDecode(geo.body) as Map)['results'] as List? ?? const [];
      if (results.isEmpty) {
        _snack(_t('Place not found.', 'Lugar no encontrado.'));
        return;
      }
      final first = results.first as Map;
      final fc = await http.get(
        Uri.https('api.open-meteo.com', '/v1/forecast', {
          'latitude': '${first['latitude']}',
          'longitude': '${first['longitude']}',
          'current':
              'temperature_2m,relative_humidity_2m,surface_pressure,weather_code',
        }),
      );
      final current = (jsonDecode(fc.body) as Map)['current'] as Map;
      await _repo.companionRepository.logWeather(
        temperatureC: (current['temperature_2m'] as num?)?.toDouble(),
        pressureHpa: (current['surface_pressure'] as num?)?.toDouble(),
        humidityPct: (current['relative_humidity_2m'] as num?)?.toDouble(),
        condition: place,
        source: 'open-meteo',
      );
      await _repo.recordNetworkCall(
        endpointClass: 'weather_lookup',
        detail: place,
        outcome: 'ok',
        responseBytes: fc.bodyBytes.length,
      );
      await _load();
      _snack(_t('Weather logged.', 'Clima registrado.'));
    } catch (e) {
      await _repo.recordNetworkCall(
        endpointClass: 'weather_lookup',
        detail: place,
        outcome: 'error',
      );
      _snack(_t('Weather fetch failed: $e', 'Falló el clima: $e'));
    }
  }

  Future<void> _funnel(String event) async {
    final key = 'funnel_$event';
    final current = int.tryParse(await _repo.getSetting(key) ?? '') ?? 0;
    await _repo.setSetting(key, '${current + 1}');
  }

  Future<void> _shareCsv() async {
    await _funnel('csv_export');
    final csv = buildLogsCsv(
      symptoms: await _repo.symptoms(),
      sleep: _sleep,
      energy: _energy,
      weather: _weather,
      customLogs: _customLogs,
      flares: _flares,
    );
    final folder = await getApplicationDocumentsDirectory();
    final file = File('${folder.path}/zebra-guardian-logs.csv');
    await file.writeAsString(csv, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: _t('Zebra Guardian logs (CSV)', 'Registros Zebra Guardian'),
      ),
    );
    // Review prompt after the report payoff, once, dismissible.
    if (!mounted) return;
    if (await _repo.getSetting('review_prompt_shown') == 'true') return;
    await _repo.setSetting('review_prompt_shown', 'true');
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_t('Did that help?', '¿Te ayudó?')),
        content: Text(
          _t(
            'A store review helps other zebras find Zebra Guardian.',
            'Una reseña ayuda a otras cebras a encontrar Zebra Guardian.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(_t('Not now', 'Ahora no')),
          ),
        ],
      ),
    );
  }

  Future<void> _importHealth() async {
    final rows = parseHealthImport(_importText.text);
    if (rows.isEmpty) {
      _snack(_t('Nothing readable in that text.', 'Nada legible ahí.'));
      return;
    }
    var imported = 0;
    for (final r in rows) {
      if (r.kind == 'sleep') {
        final end =
            r.end ?? r.start.add(Duration(minutes: (r.value * 60).round()));
        await _repo.companionRepository.logSleep(
          startedAt: r.start,
          endedAt: end,
          notes: 'Health Connect import',
        );
        imported++;
      } else if (r.kind == 'heart_rate') {
        await _repo.logVitals(
          position: 'Sitting',
          heartRate: r.value.round(),
          notes: 'Health Connect import',
          at: r.start,
        );
        imported++;
      }
    }
    await _load();
    _snack(
      _t(
        'Imported $imported of ${rows.length} rows.',
        'Importadas $imported de ${rows.length} filas.',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final openFlares = _flares.where(
      (f) => f.status == FlareEpisode.kStatusConfirmed && f.endedAt == null,
    );
    final openFlare = openFlares.isEmpty ? null : openFlares.first;
    return Scaffold(
      appBar: AppBar(title: Text(_t('Zara & Companion', 'Zara y Compañero'))),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                _checkInGrid(),
                const SizedBox(height: 12),
                _section(_t('Ask Zara', 'Pregunta a Zara'), Icons.pets, [
                  const Center(child: ZebraMascot(size: 72)),
                  Text(
                    _t(
                      'Zara listens, shows her work, and keeps everything '
                          'on this phone. No credits, no diagnosis, no doses.',
                      'Zara escucha, muestra su trabajo y guarda todo en '
                          'este teléfono. Sin créditos, sin diagnósticos, sin dosis.',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final q in [
                        _t('Prepare my visit', 'Prepara mi visita'),
                        _t('What changed?', '¿Qué cambió?'),
                        _t('Any patterns?', '¿Algún patrón?'),
                      ])
                        ActionChip(
                          label: Text(q),
                          onPressed: () => _askZara(q),
                        ),
                    ],
                  ),
                  VoiceTextField(
                    controller: _question,
                    labelText: _t('Your question', 'Tu pregunta'),
                  ),
                  FilledButton(
                    onPressed: () => _askZara(_question.text),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 56),
                    ),
                    child: Text(_t('Ask', 'Preguntar')),
                  ),
                  if (_zaraAnswer != null) ...[
                    const SizedBox(height: 8),
                    SelectableText(_zaraAnswer!),
                    TextButton(
                      onPressed: () => setState(() => _zaraAnswer = null),
                      child: Text(_t('Clear answer', 'Borrar respuesta')),
                    ),
                  ],
                  Text(
                    _t(
                      'Pattern clues only — not medical advice.',
                      'Solo pistas de patrones — no es consejo médico.',
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                _section(_t('Sleep', 'Sueño'), Icons.bedtime, [
                  Text(
                    '${_t('Hours', 'Horas')}: ${_sleepHours.toStringAsFixed(1)}',
                  ),
                  Slider(
                    value: _sleepHours,
                    min: 0,
                    max: 14,
                    divisions: 28,
                    onChanged: (v) => setState(() => _sleepHours = v),
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (var i = 0; i <= 5; i++)
                        ChoiceChip(
                          label: Text('$i'),
                          selected: _sleepQuality == i,
                          onSelected: (_) => setState(() => _sleepQuality = i),
                        ),
                    ],
                  ),
                  FilledButton(
                    onPressed: () async {
                      final end = DateTime.now();
                      await _repo.companionRepository.logSleep(
                        startedAt: end.subtract(
                          Duration(minutes: (_sleepHours * 60).round()),
                        ),
                        endedAt: end,
                        quality: _sleepQuality,
                      );
                      await _load();
                    },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 56),
                    ),
                    child: Text(_t('Log sleep', 'Registrar sueño')),
                  ),
                  for (final s in _sleep.take(5))
                    ListTile(
                      title: Text(
                        '${s.hours.toStringAsFixed(1)} h · ${s.quality}/5',
                      ),
                      subtitle: Text(s.endedAt.toLocal().toString()),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          await _repo.companionRepository.deleteSleep(s.id);
                          await _load();
                        },
                      ),
                    ),
                ]),
                const SizedBox(height: 12),
                _section(
                  _t('Spoon budget', 'Presupuesto de cucharas'),
                  Icons.battery_charging_full,
                  [
                    Text(
                      '${_t('Daily budget', 'Presupuesto diario')}: '
                      '${_spoonBudget.toStringAsFixed(0)}',
                    ),
                    Slider(
                      value: _spoonBudget,
                      min: 4,
                      max: 24,
                      divisions: 20,
                      onChanged: (v) async {
                        setState(() => _spoonBudget = v);
                        await _repo.setSetting('spoon_budget', '$v');
                      },
                    ),
                    TextField(
                      controller: _activity,
                      decoration: InputDecoration(
                        labelText: _t('Activity', 'Actividad'),
                      ),
                    ),
                    Text(
                      '${_t('Spoons', 'Cucharas')}: ${_spoons.toStringAsFixed(1)}',
                    ),
                    Slider(
                      value: _spoons,
                      min: 0.5,
                      max: 8,
                      divisions: 15,
                      onChanged: (v) => setState(() => _spoons = v),
                    ),
                    FilledButton(
                      onPressed: () async {
                        if (_activity.text.trim().isEmpty) return;
                        await _repo.companionRepository.logEnergy(
                          activity: _activity.text,
                          spoons: _spoons,
                        );
                        _activity.clear();
                        await _load();
                      },
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 56),
                      ),
                      child: Text(_t('Spend spoons', 'Gastar cucharas')),
                    ),
                    for (final e in _energy.take(5))
                      ListTile(
                        title: Text('${e.activity} · ${e.spoons}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            await _repo.companionRepository.deleteEnergy(e.id);
                            await _load();
                          },
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                _section(_t('Flare', 'Brote'), Icons.local_fire_department, [
                  if (openFlare != null)
                    Text(
                      '${_t('Open since', 'Activo desde')} '
                      '${openFlare.startedAt.toLocal()} · '
                      '${openFlare.severity ?? '—'}/5',
                    ),
                  Text(
                    '${_t('Peak severity', 'Gravedad máxima')}: $_flareSeverity/5',
                  ),
                  Slider(
                    value: _flareSeverity.toDouble(),
                    min: 0,
                    max: 5,
                    divisions: 5,
                    onChanged: (v) =>
                        setState(() => _flareSeverity = v.round()),
                  ),
                  TextField(
                    controller: _flareTriggers,
                    decoration: InputDecoration(
                      labelText: _t('Suspected triggers', 'Posibles causas'),
                    ),
                  ),
                  TextField(
                    controller: _flareHelped,
                    decoration: InputDecoration(
                      labelText: _t('What helped', 'Qué ayudó'),
                    ),
                  ),
                  FilledButton(
                    onPressed: () async {
                      final now = DateTime.now();
                      if (openFlare == null) {
                        await _repo.episodeRepository.upsertEpisode(
                          FlareEpisode(
                            id: newId(),
                            packId: _packId,
                            startedAt: now,
                            status: FlareEpisode.kStatusConfirmed,
                            origin: FlareEpisode.kOriginUser,
                            createdAt: now,
                            updatedAt: now,
                            severity: _flareSeverity,
                            triggers: _flareTriggers.text.trim(),
                            whatHelped: _flareHelped.text.trim(),
                          ),
                        );
                      } else {
                        await _repo.episodeRepository.upsertEpisode(
                          openFlare.copyWith(
                            endedAt: now,
                            updatedAt: now,
                            severity: _flareSeverity,
                            triggers: _flareTriggers.text.trim(),
                            whatHelped: _flareHelped.text.trim(),
                          ),
                        );
                      }
                      await _load();
                    },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 56),
                    ),
                    child: Text(
                      openFlare == null
                          ? _t('Start flare', 'Iniciar brote')
                          : _t('End flare', 'Terminar brote'),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                _section(_t('Weather', 'Clima'), Icons.cloud, [
                  Text(
                    _t(
                      'Optional. Fetching sends only the place name you '
                          'type, and is recorded in your privacy ledger.',
                      'Opcional. Solo se envía el lugar que escribas, '
                          'y queda en tu registro de privacidad.',
                    ),
                  ),
                  TextField(
                    controller: _place,
                    decoration: InputDecoration(
                      labelText: _t('Place (city)', 'Lugar (ciudad)'),
                    ),
                  ),
                  FilledButton(
                    onPressed: _fetchWeather,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 56),
                    ),
                    child: Text(_t('Fetch weather', 'Obtener clima')),
                  ),
                  for (final w in _weather.take(3))
                    ListTile(
                      title: Text(
                        '${w.condition} · ${w.pressureHpa?.toStringAsFixed(0) ?? '—'} hPa · '
                        '${w.temperatureC?.toStringAsFixed(0) ?? '—'}°C',
                      ),
                      subtitle: Text(w.source),
                    ),
                ]),
                const SizedBox(height: 12),
                _section(
                  _t('Custom trackers', 'Registros personalizados'),
                  Icons.tune,
                  [
                    TextField(
                      controller: _trackerName,
                      decoration: InputDecoration(
                        labelText: _t('Name', 'Nombre'),
                      ),
                    ),
                    TextField(
                      controller: _trackerUnit,
                      decoration: InputDecoration(
                        labelText: _t('Unit (optional)', 'Unidad (opcional)'),
                      ),
                    ),
                    FilledButton(
                      onPressed: () async {
                        if (_trackerName.text.trim().isEmpty) return;
                        await _repo.companionRepository.addTracker(
                          name: _trackerName.text,
                          unit: _trackerUnit.text,
                        );
                        _trackerName.clear();
                        _trackerUnit.clear();
                        await _load();
                      },
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 56),
                      ),
                      child: Text(_t('Add tracker', 'Añadir registro')),
                    ),
                    TextButton(
                      onPressed: () async {
                        final presets =
                            kPackTrackerPresets[_packId] ??
                            kPackTrackerPresets['celiac']!;
                        for (final (name, unit) in presets) {
                          if (_trackers.any((t) => t.name == name)) continue;
                          await _repo.companionRepository.addTracker(
                            name: name,
                            unit: unit,
                          );
                        }
                        await _load();
                      },
                      child: Text(
                        _t(
                          'Add my condition presets',
                          'Añadir preajustes de mi condición',
                        ),
                      ),
                    ),
                    for (final tracker in _trackers)
                      ListTile(
                        title: Text(
                          '${tracker.name}${tracker.unit.isEmpty ? '' : ' (${tracker.unit})'}',
                        ),
                        subtitle: Text(
                          _customLogs
                                  .where((l) => l.trackerId == tracker.id)
                                  .isEmpty
                              ? _t('No entries', 'Sin entradas')
                              : '${_customLogs.where((l) => l.trackerId == tracker.id).first.value}',
                        ),
                        trailing: Wrap(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () async {
                                await _repo.companionRepository.logCustom(
                                  tracker: tracker,
                                  value: 1,
                                );
                                await _load();
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () async {
                                await _repo.companionRepository.deleteTracker(
                                  tracker.id,
                                );
                                await _load();
                              },
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                _section(
                  _t('Medication reminders', 'Recordatorios'),
                  Icons.medication,
                  [
                    if (_due.isEmpty)
                      Text(_t('No doses scheduled today.', 'Sin dosis hoy.')),
                    for (final d in _due)
                      ListTile(
                        title: Text(d.label),
                        subtitle: Text(
                          '${d.scheduledAt.hour}:${d.scheduledAt.minute.toString().padLeft(2, '0')}'
                          '${_snoozes.containsKey(_snoozeKey(d)) ? ' · ${_t('snoozed until', 'pospuesto hasta')} ${_snoozes[_snoozeKey(d)]}' : ''}',
                        ),
                        trailing: d.state == DoseState.due
                            ? TextButton(
                                onPressed: () async {
                                  final until = DateTime.now().add(
                                    const Duration(minutes: 30),
                                  );
                                  await _repo.setSetting(
                                    _snoozeKey(d),
                                    '${until.hour}:${until.minute.toString().padLeft(2, '0')}',
                                  );
                                  await _load();
                                },
                                child: Text(_t('Snooze 30m', 'Posponer 30m')),
                              )
                            : null,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                _section(
                  _t('Share & export', 'Compartir y exportar'),
                  Icons.share,
                  [
                    Text(
                      _t(
                        'Your data is never hostage: export, edit, and '
                            'delete are always available.',
                        'Tus datos nunca son rehenes: exportar, editar y '
                            'borrar siempre están disponibles.',
                      ),
                    ),
                    FilledButton(
                      onPressed: _shareCsv,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 56),
                      ),
                      child: Text(_t('Export CSV', 'Exportar CSV')),
                    ),
                    SwitchListTile(
                      title: Text(_t('Symptoms', 'Síntomas')),
                      value: _shareSymptoms,
                      onChanged: (v) => setState(() => _shareSymptoms = v),
                    ),
                    SwitchListTile(
                      title: Text(_t('Sleep', 'Sueño')),
                      value: _shareSleep,
                      onChanged: (v) => setState(() => _shareSleep = v),
                    ),
                    SwitchListTile(
                      title: Text(_t('Spoons', 'Cucharas')),
                      value: _shareEnergy,
                      onChanged: (v) => setState(() => _shareEnergy = v),
                    ),
                    SwitchListTile(
                      title: Text(_t('Flares', 'Brotes')),
                      value: _shareFlares,
                      onChanged: (v) => setState(() => _shareFlares = v),
                    ),
                    FilledButton(
                      onPressed: () async {
                        final text = buildCaregiverSummary(
                          spanish: _es,
                          includeSymptoms: _shareSymptoms,
                          includeSleep: _shareSleep,
                          includeEnergy: _shareEnergy,
                          includeFlares: _shareFlares,
                          symptoms: await _repo.symptoms(),
                          sleep: _sleep,
                          energy: _energy,
                          flares: _flares,
                          now: DateTime.now(),
                        );
                        await SharePlus.instance.share(ShareParams(text: text));
                      },
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 56),
                      ),
                      child: Text(
                        _t('Share caregiver summary', 'Compartir resumen'),
                      ),
                    ),
                    TextButton(
                      onPressed: () => SharePlus.instance.share(
                        ShareParams(
                          text: _t(
                            'Zebra Guardian helps me track chronic illness '
                                'by voice, on my phone: https://zebraguardian.app',
                            'Zebra Guardian me ayuda a registrar mi enfermedad '
                                'crónica por voz, en mi teléfono: https://zebraguardian.app',
                          ),
                        ),
                      ),
                      child: Text(_t('Invite someone', 'Invitar a alguien')),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _section(
                  _t('Health Connect import', 'Importar Health Connect'),
                  Icons.watch,
                  [
                    Text(
                      _t(
                        'Paste a Health Connect / wearable export '
                            '(JSON or CSV). Rows import only when you tap.',
                        'Pega una exportación de Health Connect '
                            '(JSON o CSV). Solo se importa al tocar.',
                      ),
                    ),
                    TextField(
                      controller: _importText,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText:
                            '[{"kind":"sleep","start":"...","end":"..."}]',
                      ),
                    ),
                    FilledButton(
                      onPressed: _importHealth,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 56),
                      ),
                      child: Text(_t('Import', 'Importar')),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

/// Transparent Today glance + Zara entry (v34). Every input
/// is shown; there is no opaque score. Tapping opens the
/// companion page.
class TodayGlanceCard extends StatelessWidget {
  const TodayGlanceCard({super.key, required this.repository});
  final LogRepository repository;

  Future<TodayGlance> _load() async {
    final c = repository.companionRepository;
    final budget = await repository.getSetting('spoon_budget');
    final profile = await repository.profile();
    return computeTodayGlance(
      now: DateTime.now(),
      sleep: await c.sleepEntries(),
      energy: await c.energyEntries(),
      spoonBudget: double.tryParse(budget ?? '') ?? 12,
      symptoms: await repository.symptoms(),
      flares: await repository.episodeRepository.episodes(
        packId: profile.packId,
      ),
      weather: await c.weatherEntries(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final es = context.appLanguage == AppLanguage.spanish;
    String t(String en, String esText) => es ? esText : en;
    return Card(
      child: ListTile(
        leading: const Icon(Icons.pets),
        title: Text(t('Zara & Companion', 'Zara y Compañero')),
        subtitle: FutureBuilder<TodayGlance>(
          future: _load(),
          builder: (context, snap) {
            final g = snap.data;
            if (g == null) {
              return Text(
                t(
                  'Sleep, spoons, flare, weather',
                  'Sueño, cucharas, brote, clima',
                ),
              );
            }
            return Text(
              '${t('Sleep', 'Sueño')} ${g.sleepHours?.toStringAsFixed(1) ?? '—'} h · '
              '${t('Spoons left', 'Cucharas')} ${g.spoonsLeft.toStringAsFixed(0)}/${g.spoonBudget.toStringAsFixed(0)}'
              '${g.overBudget ? ' (${t('over budget', 'sobre el presupuesto')})' : ''} · '
              '${t('Symptoms today', 'Síntomas hoy')} ${g.symptomsToday}'
              '${g.flareOpen ? ' · ${t('Flare open', 'Brote activo')}' : ''}',
            );
          },
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => CompanionPage(repository: repository),
          ),
        ),
      ),
    );
  }
}
