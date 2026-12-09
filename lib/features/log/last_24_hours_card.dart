import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/log_entries.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';

/// What was entered in the last 24 hours (owner direction,
/// 2026-12-09): shown while adding symptoms so the user can see
/// what is already on the record before adding more. All entry
/// types ride the one card — symptoms, pain, Bristol, meals,
/// medications — newest first, live-updating after a save.
class Last24HoursCard extends StatefulWidget {
  const Last24HoursCard({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<Last24HoursCard> createState() => _Last24HoursCardState();
}

class _Row {
  const _Row(this.when, this.icon, this.text);
  final DateTime when;
  final IconData icon;
  final String text;
}

class _Last24HoursCardState extends State<Last24HoursCard> {
  List<SymptomEntry> _symptoms = const [];
  List<PainEntry> _pains = const [];
  List<BristolEntry> _bristols = const [];
  List<MealEntry> _meals = const [];
  List<MedicationEntry> _meds = const [];
  final List<StreamSubscription<dynamic>> _subs = [];

  @override
  void initState() {
    super.initState();
    final repo = widget.repository;
    _subs.addAll([
      repo.watchSymptoms().listen((v) => _update(() => _symptoms = v)),
      repo.watchPains().listen((v) => _update(() => _pains = v)),
      repo.watchBristols().listen((v) => _update(() => _bristols = v)),
      repo.watchMeals().listen((v) => _update(() => _meals = v)),
      repo.watchMedications().listen((v) => _update(() => _meds = v)),
    ]);
  }

  void _update(void Function() apply) {
    if (!mounted) return;
    setState(apply);
  }

  @override
  void dispose() {
    for (final sub in _subs) {
      sub.cancel();
    }
    super.dispose();
  }

  String _time(DateTime when, bool spanish) {
    final minute = when.minute.toString().padLeft(2, '0');
    if (spanish) return '${when.hour}:$minute';
    final hour12 = when.hour % 12 == 0 ? 12 : when.hour % 12;
    return '$hour12:$minute ${when.hour < 12 ? 'AM' : 'PM'}';
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    final spanish = Localizations.localeOf(context).languageCode == 'es';
    final cutoff = DateTime.now().subtract(const Duration(hours: 24));
    bool recent(DateTime t) => !t.isBefore(cutoff);
    final rows = <_Row>[
      for (final e in _symptoms.where((e) => recent(e.timestamp)))
        _Row(
          e.timestamp,
          Icons.healing_outlined,
          '${e.symptom} · ${e.severity}/5',
        ),
      for (final e in _pains.where((e) => recent(e.timestamp)))
        _Row(
          e.timestamp,
          Icons.bolt_outlined,
          '${s.dailyPainTitle} · ${e.level}/10',
        ),
      for (final e in _bristols.where((e) => recent(e.timestamp)))
        _Row(
          e.timestamp,
          Icons.water_drop_outlined,
          '${s.dailyBristolTitle} · ${e.type}/7',
        ),
      for (final e in _meals.where((e) => recent(e.timestamp)))
        _Row(
          e.timestamp,
          Icons.restaurant_outlined,
          '${e.mealType}: ${e.foods.join(', ')}',
        ),
      for (final e in _meds.where((e) => recent(e.timestamp)))
        _Row(
          e.timestamp,
          Icons.medication_outlined,
          e.dose.isEmpty ? e.name : '${e.name} ${e.dose}',
        ),
    ]..sort((a, b) => b.when.compareTo(a.when));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.history, size: 20),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    s.last24Title,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (rows.isEmpty)
              Text(s.last24Empty)
            else
              for (final row in rows.take(8))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(row.icon, size: 18),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: Text(row.text)),
                      Text(
                        _time(row.when, spanish),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
