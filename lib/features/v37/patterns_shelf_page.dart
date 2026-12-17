import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/log_entries.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../pantry/pantry.dart';
import '../shared/collapsible_section.dart';

/// v43 original adaptations from Juno/Chronic UI review:
/// per-symptom delta cards, body-region counts, reminders
/// now-line, flare shelf, pantry safe-buy list. No copied
/// copy/artwork/pricing; shopping/pantry is ZG differentiator.
class PatternsShelfPage extends StatelessWidget {
  const PatternsShelfPage({super.key, required this.repository});
  final LogRepository repository;

  Future<(List<SymptomEntry>, List<PantryItem>, TodayData)> _load() async {
    return (
      await repository.symptoms(),
      await repository.pantryItems(),
      await repository.watchTodayData().first,
    );
  }

  @override
  Widget build(BuildContext context) {
    final es = context.appLanguage == AppLanguage.spanish;
    String t(String en, String esText) => es ? esText : en;
    return Scaffold(
      appBar: AppBar(title: Text(t('Patterns & shelf', 'Patrones y estante'))),
      body: FutureBuilder<(List<SymptomEntry>, List<PantryItem>, TodayData)>(
        future: _load(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final (symptoms, pantry, today) = snap.data!;
          final now = DateTime.now();
          final byName = <String, List<SymptomEntry>>{};
          for (final s in symptoms) {
            byName.putIfAbsent(s.symptom, () => []).add(s);
          }
          final cards = byName.entries.toList()
            ..sort((a, b) => b.value.length.compareTo(a.value.length));
          final regions = <String, int>{};
          for (final s in symptoms) {
            if (s.bodySite.isNotEmpty) {
              regions[s.bodySite] = (regions[s.bodySite] ?? 0) + 1;
            }
          }
          final low = pantry.where((p) => p.quantity <= 1).toList();
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              CollapsibleSection(
                title: t(
                  'Per-symptom change (14 days vs prior 14)',
                  'Cambio por síntoma (14 días vs 14 previos)',
                ),
                storageKey: 'patterns-per-symptom',
                icon: Icons.trending_up,
                count: cards.take(8).length,
                children: [
                  if (cards.isEmpty)
                    Text(
                      t(
                        'Log a symptom to see change cards.',
                        'Registra un síntoma para ver cambios.',
                      ),
                    ),
                  for (final e in cards.take(8))
                    Builder(
                      builder: (_) {
                        final recent = e.value.where(
                          (s) => s.timestamp.isAfter(
                            now.subtract(const Duration(days: 14)),
                          ),
                        );
                        final prior = e.value.where(
                          (s) =>
                              !s.timestamp.isAfter(
                                now.subtract(const Duration(days: 14)),
                              ) &&
                              s.timestamp.isAfter(
                                now.subtract(const Duration(days: 28)),
                              ),
                        );
                        double avg(Iterable<SymptomEntry> xs) => xs.isEmpty
                            ? 0
                            : xs
                                      .map((s) => s.severity)
                                      .reduce((a, b) => a + b) /
                                  xs.length;
                        final delta = avg(recent) - avg(prior);
                        final flares = recent
                            .where((s) => s.severity >= 4)
                            .length;
                        return Card(
                          child: ListTile(
                            title: Text(e.key),
                            subtitle: Text(
                              'n=${e.value.length} · Δ ${delta >= 0 ? '+' : ''}${delta.toStringAsFixed(1)} · ${t('severe', 'grave')} $flares',
                            ),
                            trailing: Icon(
                              delta > 0.3
                                  ? Icons.trending_up
                                  : delta < -0.3
                                  ? Icons.trending_down
                                  : Icons.trending_flat,
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              CollapsibleSection(
                title: t('Body regions logged', 'Zonas del cuerpo'),
                storageKey: 'patterns-regions',
                icon: Icons.accessibility_new_outlined,
                children: [
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final k in kBodySiteKeys)
                        Chip(label: Text('$k · ${regions[k] ?? 0}')),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              CollapsibleSection(
                title: t('Reminders timeline', 'Línea de recordatorios'),
                storageKey: 'patterns-reminders',
                icon: Icons.schedule,
                count: today.dueDoses.length,
                children: [
                  ListTile(
                    leading: const Icon(Icons.schedule),
                    title: Text(t('Now', 'Ahora')),
                    subtitle: Text(
                      '${now.hour}:${now.minute.toString().padLeft(2, '0')}',
                    ),
                  ),
                  for (final d in today.dueDoses)
                    ListTile(
                      leading: Icon(
                        d.scheduledAt.isBefore(now)
                            ? Icons.alarm_on
                            : Icons.alarm,
                      ),
                      title: Text(d.schedule.name),
                      subtitle: Text(
                        '${d.scheduledAt.hour}:${d.scheduledAt.minute.toString().padLeft(2, '0')}',
                      ),
                    ),
                  if (today.dueDoses.isEmpty)
                    Text(t('No doses due today.', 'Sin dosis hoy.')),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              CollapsibleSection(
                title: t('Flare shelf', 'Estante para brotes'),
                storageKey: 'patterns-flare-shelf',
                icon: Icons.favorite_outline,
                children: [
                  for (final item in [
                    t(
                      'Rest first: cancel one non-essential task.',
                      'Descansa primero: cancela una tarea no esencial.',
                    ),
                    t(
                      'Safe snack: check pantry verdict before eating.',
                      'Snack seguro: revisa el veredicto antes de comer.',
                    ),
                    t(
                      'Gentle move: short walk or stretch if able.',
                      'Movimiento suave: caminata corta o estirar si puedes.',
                    ),
                    t(
                      'Note what helped for your doctor report.',
                      'Anota qué ayudó para tu informe.',
                    ),
                  ])
                    ListTile(
                      leading: const Icon(Icons.favorite_outline),
                      title: Text(item),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              CollapsibleSection(
                title: t(
                  'Safe-buy list (pantry low stock)',
                  'Compra segura (poco en despensa)',
                ),
                storageKey: 'patterns-safe-buy',
                icon: Icons.shopping_basket_outlined,
                count: low.length,
                children: [
                  if (low.isEmpty)
                    Text(
                      t(
                        'Nothing low. Scan a barcode before buying a new food.',
                        'Nada bajo. Escanea el código antes de comprar.',
                      ),
                    ),
                  for (final p in low)
                    ListTile(
                      leading: const Icon(Icons.shopping_basket_outlined),
                      title: Text(p.name),
                      subtitle: Text(
                        t(
                          'Qty ${p.quantity} · re-scan label: recipes change.',
                          'Cant. ${p.quantity} · reescanea: las recetas cambian.',
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
