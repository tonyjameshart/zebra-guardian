import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../core/database/log_repository.dart';
import '../../core/patterns/streak.dart';
import '../../theme.dart';
import '../companion/companion_page.dart';
import 'v37_core.dart';
import 'v37_ui.dart';

(String, String, IconData, String, String) _widgetMeta(
  BuildContext c,
  String id,
) {
  final es = v37Es(c);
  return switch (id) {
    'hrv' => (
      'HRV',
      es ? 'Variabilidad cardíaca' : 'Heart-rate variability',
      Icons.monitor_heart_outlined,
      es ? 'Conecta una fuente de datos' : 'Connect a data source',
      'connect',
    ),
    'mood' => (
      es ? 'Ánimo' : 'Mood',
      es ? 'Tus registros de ánimo' : 'Your mood check-ins',
      Icons.sentiment_satisfied_outlined,
      es ? 'Registra tu ánimo' : 'Log your mood',
      'log',
    ),
    'heart_rate' => (
      es ? 'Frecuencia cardíaca' : 'Heart rate',
      es ? 'Lecturas recientes' : 'Recent readings',
      Icons.favorite_outline,
      es ? 'Conecta una fuente de datos' : 'Connect a data source',
      'connect',
    ),
    'weather' => (
      es ? 'Clima' : 'Weather',
      es ? 'Condiciones locales' : 'Local conditions',
      Icons.wb_sunny_outlined,
      es ? 'Añade tu zona' : 'Add your area',
      'area',
    ),
    'air_pressure' => (
      es ? 'Presión del aire' : 'Air pressure',
      es ? 'Lecturas locales' : 'Local readings',
      Icons.speed_outlined,
      es ? 'Añade tu zona' : 'Add your area',
      'area',
    ),
    'steps' => (
      es ? 'Pasos' : 'Steps',
      es ? 'Actividad diaria' : 'Daily activity',
      Icons.directions_walk,
      es ? 'Conecta una fuente de datos' : 'Connect a data source',
      'connect',
    ),
    'sleep' => (
      es ? 'Sueño' : 'Sleep',
      es ? 'Tu descanso reciente' : 'Your recent rest',
      Icons.nightlight_outlined,
      es ? 'Conecta una fuente de datos' : 'Connect a data source',
      'connect',
    ),
    _ => (
      es ? 'Racha' : 'Streak',
      es ? 'Tu jardín crece' : 'Your garden grows',
      Icons.local_florist_outlined,
      es ? 'Registra hoy' : 'Log today',
      'log',
    ),
  };
}

class InsightsWidgetsSection extends StatefulWidget {
  const InsightsWidgetsSection({super.key, required this.repository});
  final LogRepository repository;
  @override
  State<InsightsWidgetsSection> createState() => _InsightsWidgetsSectionState();
}

class _InsightsWidgetsSectionState extends State<InsightsWidgetsSection> {
  List<String> _order = const ['steps', 'sleep', 'streak'];
  Map<String, String> _values = const {};
  String _area = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = widget.repository;
    final store = V37Store(repo);
    final saved = await store.readList('v37_insights_widgets');
    final order = saved.isEmpty
        ? <String>['steps', 'sleep', 'streak']
        : saved.map((e) => '$e').where(kWidgetIds.contains).toList();
    final symptoms = await repo.symptoms();
    final vitals = await repo.vitals();
    final sleep = await repo.companionRepository.sleepEntries();
    final weather = await repo.companionRepository.weatherEntries();
    final area = await repo.getSetting('v37_weather_area') ?? '';
    final streak = StreakCalculator.currentStreak(
      symptoms.map((e) => e.timestamp),
    );
    final mood = symptoms.where(
      (e) =>
          e.symptom.toLowerCase().contains('mood') ||
          e.symptom.toLowerCase().contains('ánimo'),
    );
    final hr = vitals.where((v) => v.heartRate != null);
    if (!mounted) return;
    setState(() {
      _order = order;
      _area = area;
      _values = {
        if (mood.isNotEmpty)
          'mood': '${mood.first.symptom} · ${mood.first.severity}/10',
        if (hr.isNotEmpty) 'heart_rate': '${hr.first.heartRate} bpm',
        if (sleep.isNotEmpty)
          'sleep': '${sleep.first.hours.toStringAsFixed(1)} h',
        if (weather.isNotEmpty && weather.first.temperatureC != null)
          'weather':
              '${weather.first.temperatureC!.toStringAsFixed(0)}°C'
              '${weather.first.condition.isEmpty ? '' : ' · ${weather.first.condition}'}',
        if (weather.isNotEmpty && weather.first.pressureHpa != null)
          'air_pressure':
              '${weather.first.pressureHpa!.toStringAsFixed(0)} hPa',
        'streak': '$streak',
      };
    });
  }

  Future<void> _saveOrder(List<String> order) async {
    setState(() => _order = order);
    await V37Store(widget.repository).write('v37_insights_widgets', order);
  }

  Future<void> _addSheet() async {
    final es = v37Es(context);
    final missing = kWidgetIds.where((id) => !_order.contains(id)).toList();
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text(
              es ? 'Añadir widgets' : 'Add Widgets',
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            Text(
              es
                  ? 'Elige qué aparece en Insights.'
                  : 'Choose what appears in Insights.',
            ),
            if (missing.isEmpty)
              ListTile(
                leading: const Icon(Icons.check_circle),
                title: Text(
                  es
                      ? 'Todos los widgets están aquí'
                      : 'All widgets are on Insights',
                ),
              )
            else ...[
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    _saveOrder([..._order, ...missing]);
                    Navigator.pop(ctx);
                  },
                  child: Text(es ? 'Añadir todos' : 'Add all'),
                ),
              ),
              for (final id in missing)
                ListTile(
                  minTileHeight: 64,
                  leading: Icon(_widgetMeta(ctx, id).$3),
                  title: Text(_widgetMeta(ctx, id).$1),
                  subtitle: Text(_widgetMeta(ctx, id).$2),
                  trailing: IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    tooltip: es ? 'Añadir' : 'Add',
                    onPressed: () {
                      _saveOrder([..._order, id]);
                      Navigator.pop(ctx);
                    },
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  void _route(String kind) {
    if (kind == 'area') {
      Navigator.of(context)
          .push(
            MaterialPageRoute<void>(
              builder: (_) => YourAreaPage(repository: widget.repository),
            ),
          )
          .then((_) => _load());
    } else {
      // Honest route: existing Connections/import in Companion.
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CompanionPage(repository: widget.repository),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final es = v37Es(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _order.length; i++) _widgetCard(context, i),
        v37Pill(
          context,
          es ? 'Añadir widgets +' : 'Add Widgets +',
          filled: false,
          onPressed: _addSheet,
        ),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }

  Widget _widgetCard(BuildContext context, int index) {
    final id = _order[index];
    final es = v37Es(context);
    final meta = _widgetMeta(context, id);
    final value = _values[id];
    final isStreak = id == 'streak';
    return v37Card(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(meta.$3),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meta.$1,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      value == null
                          ? '—'
                          : isStreak
                          ? (es
                                ? '$value días'
                                : '$value day${value == '1' ? '' : 's'}')
                          : value,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    Text(
                      isStreak
                          ? (es
                                ? 'Tu jardín crece con cada registro. Sin culpa en días difíciles.'
                                : 'Your garden grows with each log. No shame on hard days.')
                          : meta.$2,
                    ),
                    if ((id == 'weather' || id == 'air_pressure') &&
                        _area.isNotEmpty)
                      Text(_area),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: es ? 'Opciones del widget' : 'Widget options',
                onSelected: (v) {
                  final order = [..._order];
                  if (v == 'remove') order.removeAt(index);
                  if (v == 'up' && index > 0) {
                    order.insert(index - 1, order.removeAt(index));
                  }
                  if (v == 'down' && index < order.length - 1) {
                    order.insert(index + 1, order.removeAt(index));
                  }
                  _saveOrder(order);
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'up',
                    child: Text(es ? 'Mover arriba' : 'Move up'),
                  ),
                  PopupMenuItem(
                    value: 'down',
                    child: Text(es ? 'Mover abajo' : 'Move down'),
                  ),
                  PopupMenuItem(
                    value: 'remove',
                    child: Text(es ? 'Quitar' : 'Remove'),
                  ),
                ],
              ),
            ],
          ),
          if (value == null || meta.$5 == 'area') ...[
            const SizedBox(height: AppSpacing.sm),
            v37Pill(context, meta.$4, onPressed: () => _route(meta.$5)),
          ],
        ],
      ),
    );
  }
}

class YourAreaPage extends StatefulWidget {
  const YourAreaPage({super.key, required this.repository});
  final LogRepository repository;
  @override
  State<YourAreaPage> createState() => _YourAreaPageState();
}

class _YourAreaPageState extends State<YourAreaPage> {
  final _controller = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    widget.repository.getSetting('v37_weather_area').then((v) {
      if (mounted && v != null) _controller.text = v;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final place = _controller.text.trim();
    if (place.isEmpty) return;
    setState(() => _busy = true);
    await widget.repository.setSetting('v37_weather_area', place);
    // Same Open-Meteo lookup as Companion, ledger-recorded.
    try {
      final geo = await http.get(
        Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
          'name': place,
          'count': '1',
        }),
      );
      final results =
          (jsonDecode(geo.body) as Map)['results'] as List? ?? const [];
      if (results.isNotEmpty) {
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
        await widget.repository.companionRepository.logWeather(
          temperatureC: (current['temperature_2m'] as num?)?.toDouble(),
          pressureHpa: (current['surface_pressure'] as num?)?.toDouble(),
          humidityPct: (current['relative_humidity_2m'] as num?)?.toDouble(),
          condition: place,
          source: 'open-meteo',
        );
        await widget.repository.recordNetworkCall(
          endpointClass: 'weather_lookup',
          detail: place,
          outcome: 'ok',
          responseBytes: fc.bodyBytes.length,
        );
      }
    } catch (_) {
      await widget.repository.recordNetworkCall(
        endpointClass: 'weather_lookup',
        detail: place,
        outcome: 'error',
      );
    }
    if (mounted) {
      setState(() => _busy = false);
      v37Snack(context, v37T(context, 'Area saved.', 'Zona guardada.'));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(v37T(context, 'Your area', 'Tu zona')),
        actions: [
          TextButton(
            onPressed: _busy ? null : _save,
            child: Text(v37T(context, 'Save', 'Guardar')),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          TextField(
            controller: _controller,
            decoration: InputDecoration(
              hintText: v37T(context, 'Town or city', 'Pueblo o ciudad'),
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            v37T(
              context,
              'Used only to look up local weather. You can also use '
                  'coarse device location instead, in Zara & Companion.',
              'Solo se usa para buscar el clima local. También puedes '
                  'usar ubicación aproximada en Zara y Compañero.',
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          v37Pill(
            context,
            v37T(context, 'Save area', 'Guardar zona'),
            onPressed: _busy ? null : _save,
          ),
        ],
      ),
    );
  }
}
