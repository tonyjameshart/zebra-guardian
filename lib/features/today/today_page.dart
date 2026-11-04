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
              _dateLine(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    _greeting(),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                _streakPill(context, data),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            if (!data.hasHistory) ...[
              _welcomeCard(context),
              const SizedBox(height: AppSpacing.md),
            ],
            _scanCard(context),
            const SizedBox(height: AppSpacing.md),
            _countsRow(context, data),
            if (data.dueDoses.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              _nextMedCard(context, data.dueDoses),
            ],
            const SizedBox(height: AppSpacing.lg),
            Text('Quick log', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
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
                  color: context.tokens.mustard,
                  child: ListTile(
                    leading: Icon(Icons.replay, color: context.tokens.ink),
                    title: Text(
                      'Repeat last meal',
                      style: TextStyle(color: context.tokens.ink),
                    ),
                    subtitle: Text(
                      '${data.lastMeal!.mealType}: '
                      '${data.lastMeal!.foods.isEmpty ? '(no foods listed)' : data.lastMeal!.foods.join(', ')}',
                      style: TextStyle(
                        color: context.tokens.ink.withValues(alpha: 0.75),
                      ),
                    ),
                    trailing: FilledButton(
                      onPressed: () => _relogMeal(
                        mealType: data.lastMeal!.mealType,
                        foods: data.lastMeal!.foods,
                        glutenFree: data.lastMeal!.glutenFree,
                        ateOut: data.lastMeal!.ateOut,
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor:
                            Theme.of(context).colorScheme.surfaceContainerLowest,
                        foregroundColor: context.tokens.ink,
                        minimumSize: const Size(0, 40),
                      ),
                      child: const Text('Log it'),
                    ),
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

  /// The header pill from the FigCraft design: whole days since the
  /// last logged gluten slip, from [TodayData.glutenFreeDays]. A count
  /// only, in the design's sage pill. Before any slip is ever logged
  /// it says so rather than inventing a number.
  Widget _streakPill(BuildContext context, TodayData data) {
    final days = data.glutenFreeDays;
    final label = switch (days) {
      null => 'No slips logged',
      0 => 'Slip today',
      1 => '1 day GF',
      final d => '$d days GF',
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: context.tokens.sage,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// The design's three white count cards: meals today, check-ins
  /// (symptoms + medications logged today), and the live pantry
  /// count from the pantry stream.
  Widget _countsRow(BuildContext context, TodayData data) {
    return StreamBuilder(
      stream: widget.repository.watchPantryItems(),
      builder: (context, pantrySnapshot) {
        final pantryCount = pantrySnapshot.data?.length;
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _countCard(
                    context, '${data.todayMeals.length}', 'Meals today'),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _countCard(
                  context,
                  '${data.todaySymptoms.length + data.todayMedications.length}',
                  'Check-ins',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _countCard(
                  context,
                  pantryCount == null ? '-' : '$pantryCount',
                  'Pantry items',
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _countCard(BuildContext context, String value, String label) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.md,
        ),
        child: Column(
          children: [
            Text(value, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Glanceable next-med card (design): the next due or upcoming dose
  /// today, shown as a TIME ONLY (privacy rule: no med names on
  /// glanceable surfaces), with an On track / Due now pill. The full
  /// actionable dose list stays in [_dueCard] below.
  Widget _nextMedCard(BuildContext context, List<DueDose> doses) {
    final theme = Theme.of(context);
    DueDose? next;
    for (final dose in doses) {
      if (dose.state == DoseState.due || dose.state == DoseState.upcoming) {
        next = dose;
        break;
      }
    }
    final Widget pill;
    if (next == null) {
      pill = const SizedBox.shrink();
    } else if (next.state == DoseState.due) {
      pill = _statusPill(context, 'Due now', context.tokens.mustard,
          context.tokens.ink);
    } else {
      pill = _statusPill(context, 'On track', context.tokens.sage,
          Colors.white);
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Next med',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    next == null
                        ? 'None left today'
                        : '${_time(next.scheduledAt)} today',
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              ),
            ),
            pill,
          ],
        ),
      ),
    );
  }

  Widget _statusPill(
    BuildContext context,
    String label,
    Color background,
    Color foreground,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 12,
          fontWeight: FontWeight.w600,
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
      color: context.tokens.terracotta,
      child: InkWell(
        borderRadius: BorderRadius.circular(context.tokens.cardRadius),
        onTap: widget.onScan,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              const Icon(
                Icons.qr_code_scanner,
                size: 40,
                color: Colors.white,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Scan a food',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const Text(
                      'Check the label for gluten '
                      'and wheat before you eat',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }

  /// The design's quick-log pills. The Log tab is one form (symptom,
  /// meal, medication, vitals), so every pill routes to the same
  /// existing quick-log action; Mood rides along as the design's
  /// fourth check-in entry point, it does not invent a new log type.
  Widget _quickLogRow(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget pill(String label) {
      return Expanded(
        child: OutlinedButton(
          onPressed: widget.onQuickLog,
          style: OutlinedButton.styleFrom(
            backgroundColor: scheme.surfaceContainerLowest,
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            minimumSize: const Size(0, 48),
          ),
          child: Text(label),
        ),
      );
    }

    return Row(
      children: [
        pill('Meal'),
        const SizedBox(width: AppSpacing.sm),
        pill('Symptom'),
        const SizedBox(width: AppSpacing.sm),
        pill('Med'),
        const SizedBox(width: AppSpacing.sm),
        pill('Mood'),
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
