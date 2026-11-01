import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/product.dart';
import '../../core/patterns/pattern_detector.dart';
import '../../theme.dart';
import '../../theme/zebra_mascot.dart';
import '../medications/medication_schedule.dart';

/// Today: the dashboard. A greeting, the streak, today's counts, one
/// tap to scan, one tap to log, favorites and repeat-last for the meals
/// that recur, a pattern teaser when the detector has a candidate, and
/// today's entries with delete.
class TodayPage extends StatefulWidget {
  const TodayPage({
    super.key,
    required this.repository,
    this.onQuickLog,
    this.onScan,
    this.onShowInsights,
    this.onOpenFavoriteProduct,
  });

  final LogRepository repository;
  final VoidCallback? onQuickLog;
  final VoidCallback? onScan;
  final VoidCallback? onShowInsights;
  final ValueChanged<String>? onOpenFavoriteProduct;

  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> {
  late Stream<TodayData> _stream;

  @override
  void initState() {
    super.initState();
    _stream = widget.repository.watchTodayData();
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _relogMeal({
    required String mealType,
    required List<String> foods,
    required bool glutenFree,
    required bool ateOut,
  }) async {
    await widget.repository.logMeal(
      mealType: mealType,
      foods: foods,
      glutenFree: glutenFree,
      ateOut: ateOut,
    );
    _snack('Logged again: $mealType');
  }

  Future<void> _relogFavorite(FavoriteItem favorite) async {
    if (favorite.kind == 'product') {
      final barcode = favorite.payload['barcode'];
      if (barcode is String) widget.onOpenFavoriteProduct?.call(barcode);
      return;
    }
    final payload = favorite.payload;
    await _relogMeal(
      mealType: (payload['mealType'] as String?) ?? 'Meal',
      foods: ((payload['foods'] as List?) ?? const []).cast<String>(),
      glutenFree: (payload['glutenFree'] as bool?) ?? true,
      ateOut: (payload['ateOut'] as bool?) ?? false,
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  String _dateLine() {
    final now = DateTime.now();
    return '${_weekdays[now.weekday - 1]}, ${_months[now.month - 1]} ${now.day}';
  }

  String _time(DateTime t) {
    final hour12 = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final minute = t.minute.toString().padLeft(2, '0');
    final suffix = t.hour < 12 ? 'AM' : 'PM';
    return '$hour12:$minute $suffix';
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<TodayData>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Could not load today: ${snapshot.error}'));
        }
        final data = snapshot.data;
        if (data == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text(
              _greeting(),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Text(
              _dateLine(),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (!data.hasHistory)
              _welcomeCard(context)
            else ...[
              _streakCard(context, data),
              const SizedBox(height: AppSpacing.md),
            ],
            _scanCard(context),
            const SizedBox(height: AppSpacing.md),
            _quickLogRow(context),
            if (data.dueDoses.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              _dueCard(context, data.dueDoses),
            ],
            if (data.hasHistory) ...[
              if (data.findings.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                _patternCard(context, data.findings.first),
              ],
              if (data.favorites.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Favorites',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final favorite in data.favorites)
                      ActionChip(
                        avatar: Icon(
                          favorite.kind == 'product'
                              ? Icons.qr_code_scanner
                              : Icons.star,
                          size: 18,
                        ),
                        label: Text(favorite.label),
                        onPressed: () => _relogFavorite(favorite),
                      ),
                  ],
                ),
              ],
              if (data.lastMeal != null) ...[
                const SizedBox(height: AppSpacing.md),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.replay),
                    title: const Text('Repeat last meal'),
                    subtitle: Text(
                      '${data.lastMeal!.mealType}: '
                      '${data.lastMeal!.foods.isEmpty ? '(no foods listed)' : data.lastMeal!.foods.join(', ')}',
                    ),
                    trailing: const Icon(Icons.add_circle_outline),
                    onTap: () => _relogMeal(
                      mealType: data.lastMeal!.mealType,
                      foods: data.lastMeal!.foods,
                      glutenFree: data.lastMeal!.glutenFree,
                      ateOut: data.lastMeal!.ateOut,
                    ),
                  ),
                ),
              ],
              if (data.lastSymptom != null) ...[
                const SizedBox(height: AppSpacing.md),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.healing),
                    title: Text(
                      'Latest symptom: ${data.lastSymptom!.symptom} '
                      '(severity ${data.lastSymptom!.severity} of 5)',
                    ),
                    subtitle: Text(_time(data.lastSymptom!.timestamp)),
                  ),
                ),
              ],
              if (data.recentVitals.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.monitor_heart_outlined,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              'Recent vitals',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        for (final v in data.recentVitals)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.xs,
                            ),
                            child: Row(
                              children: [
                                Expanded(child: Text(v.summary)),
                                Text(
                                  _time(v.timestamp),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall,
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  iconSize: 20,
                                  onPressed: () =>
                                      widget.repository.deleteVitals(v.id),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Logged today',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              _todayEntries(context, data),
            ],
          ],
        );
      },
    );
  }

  Widget _welcomeCard(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ZebraMascot(size: 110),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Welcome to Zebra Guardian',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Log a symptom, a meal, or a medication, and the app starts '
              'watching for patterns for you. Ten seconds a log is all it '
              'takes. Scanning a product checks its label against your '
              'allergy profile.',
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              onPressed: widget.onQuickLog,
              icon: const Icon(Icons.edit_note),
              label: const Text('Make your first log'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _streakCard(BuildContext context, TodayData data) {
    final theme = Theme.of(context);
    final todayCount =
        data.todaySymptoms.length +
        data.todayMeals.length +
        data.todayMedications.length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            Icon(
              Icons.local_fire_department,
              size: 36,
              color: data.streak > 0
                  ? theme.colorScheme.tertiary
                  : theme.colorScheme.outline,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.streak > 0
                        ? '${data.streak} day streak'
                        : 'Start a streak today',
                    style: theme.textTheme.titleLarge,
                  ),
                  Text(
                    todayCount == 0
                        ? 'Nothing logged yet today.'
                        : 'Today: ${data.todaySymptoms.length} symptoms, '
                              '${data.todayMeals.length} meals, '
                              '${data.todayMedications.length} medications.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dueCard(BuildContext context, List<DueDose> doses) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.medication,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'Medications today',
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final dose in doses)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Row(
                  children: [
                    Icon(
                      switch (dose.state) {
                        DoseState.taken => Icons.check_circle,
                        DoseState.skipped => Icons.skip_next,
                        DoseState.due => Icons.alarm,
                        DoseState.upcoming => Icons.schedule,
                      },
                      size: 20,
                      color: dose.state == DoseState.due
                          ? context.tokens.caution
                          : theme.colorScheme.primary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        '${dose.label} · ${_time(dose.scheduledAt)}'
                        '${dose.schedule.glutenStatus == MedGlutenStatus.containsGluten ? ' · contains gluten' : ''}',
                      ),
                    ),
                    if (dose.state == DoseState.due ||
                        dose.state == DoseState.upcoming) ...[
                      TextButton(
                        onPressed: () async {
                          await widget.repository.logMedication(
                            name: dose.schedule.name,
                            dose: dose.schedule.dose,
                            status: 'taken',
                          );
                          _snack('Taken: ${dose.label}');
                        },
                        child: const Text('Taken'),
                      ),
                      TextButton(
                        onPressed: () async {
                          await widget.repository.logMedication(
                            name: dose.schedule.name,
                            dose: dose.schedule.dose,
                            status: 'skipped',
                          );
                          _snack('Skipped: ${dose.label}');
                        },
                        child: const Text('Skip'),
                      ),
                    ] else
                      Text(
                        dose.state == DoseState.taken ? 'Taken' : 'Skipped',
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

  Widget _scanCard(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: widget.onScan,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Icon(
                Icons.qr_code_scanner,
                size: 40,
                color: theme.colorScheme.onPrimaryContainer,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Scan a product',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                    Text(
                      'Check a label against your allergy profile.',
                      style: TextStyle(
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quickLogRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: widget.onQuickLog,
            icon: const Icon(Icons.healing),
            label: const Text('Symptom'),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: widget.onQuickLog,
            icon: const Icon(Icons.restaurant),
            label: const Text('Meal'),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: widget.onQuickLog,
            icon: const Icon(Icons.medication),
            label: const Text('Med'),
          ),
        ),
      ],
    );
  }

  Widget _patternCard(BuildContext context, PatternFinding finding) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.secondaryContainer,
      child: ListTile(
        leading: Icon(
          Icons.insights,
          color: theme.colorScheme.onSecondaryContainer,
        ),
        title: Text(
          'Pattern to watch',
          style: TextStyle(color: theme.colorScheme.onSecondaryContainer),
        ),
        subtitle: Text(
          finding.summary,
          style: TextStyle(color: theme.colorScheme.onSecondaryContainer),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: theme.colorScheme.onSecondaryContainer,
        ),
        onTap: widget.onShowInsights,
      ),
    );
  }

  Widget _todayEntries(BuildContext context, TodayData data) {
    final total =
        data.todaySymptoms.length +
        data.todayMeals.length +
        data.todayMedications.length;
    if (total == 0) {
      return const Text(
        'Nothing yet. A quick log above keeps the streak alive.',
      );
    }
    return Column(
      children: [
        for (final e in data.todaySymptoms)
          ListTile(
            leading: const Icon(Icons.healing),
            title: Text('${e.symptom} (severity ${e.severity} of 5)'),
            subtitle: Text(_time(e.timestamp)),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => widget.repository.deleteSymptom(e.id),
            ),
          ),
        for (final e in data.todayMeals)
          ListTile(
            leading: const Icon(Icons.restaurant),
            title: Text(
              '${e.mealType}: '
              '${e.foods.isEmpty ? '(no foods listed)' : e.foods.join(', ')}',
            ),
            subtitle: Text(
              '${_time(e.timestamp)}'
              '${e.glutenFree ? ' · gluten-free' : ' · not gluten-free'}'
              '${e.ateOut ? ' · ate out' : ''}',
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => widget.repository.deleteMeal(e.id),
            ),
          ),
        for (final e in data.todayMedications)
          ListTile(
            leading: const Icon(Icons.medication),
            title: Text(e.dose.isEmpty ? e.name : '${e.name} ${e.dose}'),
            subtitle: Text(
              '${_time(e.timestamp)}${e.status == 'skipped' ? ' · skipped' : ''}',
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => widget.repository.deleteMedication(e.id),
            ),
          ),
      ],
    );
  }
}
