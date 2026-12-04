import 'package:flutter/material.dart';

import '../../core/a11y.dart';
import '../../core/database/log_repository.dart';
import '../../core/models/log_entries.dart';
import '../../core/models/product.dart';
import '../../core/patterns/pattern_detector.dart';
import '../../core/photos/photo_thumb.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../../theme/zara_alive.dart';
import '../../theme/zara_mirror.dart';
import '../demo/demo_config.dart';
import '../import/dose_by_bottle_page.dart';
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
    this.onFeelCheckIn,
    this.onVoiceLog,
  });

  final LogRepository repository;
  final VoidCallback? onQuickLog;
  final VoidCallback? onScan;
  final VoidCallback? onShowInsights;
  final ValueChanged<String>? onOpenFavoriteProduct;

  /// Opens the flare check-in (How do you feel?). Optional so the
  /// page still works pumped on its own in tests.
  final VoidCallback? onFeelCheckIn;

  /// Opens the voice log directly (product/UX audit, 2026-12-04):
  /// the feel card's copy promises "Say it, tap it, or type it",
  /// but until now saying it meant a trip through the Log hub.
  /// The voice entry on the feel card routes here, bypassing the
  /// hub. Optional, like the other callbacks.
  final VoidCallback? onVoiceLog;

  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> {
  late Stream<TodayData> _stream;

  /// All meals, for the same-as-yesterday card. Refreshed after a
  /// re-log so the card reflects the new entry.
  late Future<List<MealEntry>> _allMeals;

  @override
  void initState() {
    super.initState();
    _stream = widget.repository.watchTodayData();
    _allMeals = widget.repository.meals();
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
    // SnackBars are easy to miss with TalkBack: speak the outcome
    // too (accessibility pass 2026-11-09).
    announceForScreenReader(context, message);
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
    if (mounted) setState(() => _allMeals = widget.repository.meals());
    if (!mounted) return;
    // _snack announces as well as showing (2026-11-09).
    _snack(context.strings.loggedAgain(mealType));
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
    final s = context.strings;
    final hour = DateTime.now().hour;
    if (hour < 12) return s.goodMorning;
    if (hour < 18) return s.goodAfternoon;
    return s.goodEvening;
  }

  String _dateLine() {
    final s = context.strings;
    final now = DateTime.now();
    final weekday = s.weekdays[now.weekday - 1];
    final month = s.months[now.month - 1];
    // Spanish reads "lunes, 4 de noviembre"; English "Monday, November 4".
    return s.isSpanish
        ? '$weekday, ${now.day} de $month'
        : '$weekday, $month ${now.day}';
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
          return Center(
            child: Text(
              '${context.strings.couldNotLoadToday}: ${snapshot.error}',
            ),
          );
        }
        final data = snapshot.data;
        if (data == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, pageBottomInset(context, AppSpacing.lg)),
          children: [
            // Demo builds announce themselves at the top of Today,
            // so a demo can never be mistaken for the real app
            // (demo-build-spec.md section 2). Null in production.
            if (DemoConfig.bannerText != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: context.tokens.terracotta,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  DemoConfig.bannerText!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: context.tokens.onTerracotta,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            const Center(child: ZaraShieldBadge()),
            const SizedBox(height: AppSpacing.md),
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
                // Flexible, not fixed (accessibility pass
                // 2026-11-09): the pill sizes to its label, and
                // at 200 percent text the label alone is wider
                // than the row, which overflowed it. Capped, the
                // label wraps inside the pill instead.
                Flexible(child: _streakPill(context, data)),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            if (!data.hasHistory) ...[
              _welcomeCard(context),
              const SizedBox(height: AppSpacing.md),
            ],
            _feelCard(context),
            // A dose due now is the most time-critical thing on
            // this screen (product/UX audit, 2026-12-04): while
            // any dose is due, the actionable medications card
            // (Taken / Skip / Mark all due) sits directly under
            // the feel card, above Scan. The passive next-med
            // glance below was never a substitute for the action.
            // When nothing is due the card keeps its usual place
            // further down.
            if (data.dueDoses.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              _dueCard(context, data),
            ],
            const SizedBox(height: AppSpacing.md),
            _scanCard(context),
            const SizedBox(height: AppSpacing.md),
            _countsRow(context, data),
            if (data.dueDoses.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              _nextMedCard(context, data.dueDoses),
            ],
            const SizedBox(height: AppSpacing.lg),
            Text(context.strings.quickLog, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            _quickLogRow(context),
            _yesterdayCard(context),
            if (DateTime.now().hour >= 17 && data.todaySymptoms.isEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              _catchUpCard(context),
            ],
            if (data.hasHistory) ...[
              if (data.findings.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                _patternCard(context, data.findings.first),
              ],
              const SizedBox(height: AppSpacing.md),
              _digestCard(context, data),
              if (data.favorites.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                Text(
                  context.strings.favorites,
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
                      context.strings.repeatLastMeal,
                      style: TextStyle(color: context.tokens.ink),
                    ),
                    subtitle: Text(
                      '${_mealTypeDisplay(context, data.lastMeal!.mealType)}: '
                      '${data.lastMeal!.foods.isEmpty ? context.strings.noFoodsListed : data.lastMeal!.foods.join(', ')}',
                      // Full ink, not the old 75 percent blend: on
                      // mustard the blend fell under 4.5:1 in four
                      // of six theme combinations (2026-11-09).
                      style: TextStyle(color: context.tokens.ink),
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
                        minimumSize: const Size(0, 48),
                      ),
                      child: Text(context.strings.logIt),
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
                      context.strings.latestSymptom(
                        data.lastSymptom!.symptom,
                        data.lastSymptom!.severity,
                      ),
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
                              context.strings.recentVitals,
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
                                  tooltip: context.strings.deleteVitalsEntry,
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
                context.strings.loggedToday,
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

  /// The flare entry point: the biggest, warmest card on Today.
  /// One tap opens the check-in (feeling, symptom, severity, voice),
  /// designed to be usable one-handed, in bed, mid-flare.
  Widget _feelCard(BuildContext context) {
    final theme = Theme.of(context);
    final s = context.strings;
    return Card(
      color: context.tokens.sage,
      child: InkWell(
        borderRadius: BorderRadius.circular(context.tokens.cardRadius),
        onTap: widget.onFeelCheckIn,
        child: Semantics(
          button: true,
          label: s.howDoYouFeel,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Icon(
                  Icons.sentiment_neutral,
                  size: 40,
                  color: context.tokens.onSage,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.howDoYouFeel,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: context.tokens.onSage,
                        ),
                      ),
                      Text(
                        s.howDoYouFeelBody,
                        style: TextStyle(color: context.tokens.onSage),
                      ),
                      // Direct voice entry (product/UX audit,
                      // 2026-12-04): the copy above says "Say it,
                      // tap it, or type it" — saying it now starts
                      // here, one tap to the voice log, instead of
                      // routing through the Log hub. Nested inside
                      // the card's tap target for the check-in; the
                      // button takes its own taps.
                      if (widget.onVoiceLog != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        FilledButton.icon(
                          onPressed: widget.onVoiceLog,
                          icon: const Icon(Icons.mic, size: 20),
                          label: Text(s.quickNoteTitle),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            backgroundColor: context.tokens.paper,
                            foregroundColor: context.tokens.ink,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: context.tokens.onSage),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Same as yesterday: yesterday's meals offered back as one-tap
  /// re-logs. Most routine data is repetition; make repetition free.
  Widget _yesterdayCard(BuildContext context) {
    final s = context.strings;
    return FutureBuilder<List<MealEntry>>(
      future: _allMeals,
      builder: (context, snapshot) {
        final all = snapshot.data;
        if (all == null) return const SizedBox.shrink();
        final now = DateTime.now();
        final yesterday = DateTime(now.year, now.month, now.day - 1);
        bool isYesterday(DateTime t) =>
            t.year == yesterday.year &&
            t.month == yesterday.month &&
            t.day == yesterday.day;
        final meals =
            all.where((m) => isYesterday(m.timestamp)).take(3).toList();
        if (meals.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.sameAsYesterday,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(s.sameAsYesterdayBody),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final meal in meals)
                        ActionChip(
                          avatar: const Icon(Icons.history, size: 18),
                          label: Text(
                            meal.foods.isEmpty
                                ? _mealTypeDisplay(context, meal.mealType)
                                : '${_mealTypeDisplay(context, meal.mealType)}: '
                                    '${meal.foods.first}',
                          ),
                          onPressed: () => _relogMeal(
                            mealType: meal.mealType,
                            foods: meal.foods,
                            glutenFree: meal.glutenFree,
                            ateOut: meal.ateOut,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// End-of-day catch-up: after 5 PM, if nothing about how the day
  /// felt has been logged, one gentle invitation. No badge, no
  /// streak pressure; it simply routes to the Log tab.
  Widget _catchUpCard(BuildContext context) {
    final s = context.strings;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.anythingToAdd,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(s.anythingToAddBody),
            const SizedBox(height: AppSpacing.sm),
            FilledButton(
              onPressed: widget.onQuickLog,
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 48),
              ),
              child: Text(s.addALog),
            ),
          ],
        ),
      ),
    );
  }

  /// Display name for a canonical meal type in the app language.
  String _mealTypeDisplay(BuildContext context, String canonical) {
    const canonicalTypes = ['Breakfast', 'Lunch', 'Dinner', 'Snack'];
    final index = canonicalTypes.indexOf(canonical);
    if (index < 0) return canonical;
    return context.strings.mealTypes[index];
  }

  Widget _welcomeCard(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ZaraAlive(size: 110),
            const SizedBox(height: AppSpacing.sm),
            Text(
              context.strings.todayWelcomeTitle,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(context.strings.todayWelcomeBody),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              onPressed: widget.onQuickLog,
              icon: const Icon(Icons.edit_note),
              label: Text(context.strings.makeFirstLog),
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
    final s = context.strings;
    final days = data.glutenFreeDays;
    final label = switch (days) {
      null => s.noSlipsLogged,
      0 => s.slipToday,
      1 => s.oneDayGlutenFree(),
      final d => s.daysGlutenFree(d),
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
        style: TextStyle(
          color: context.tokens.onSage,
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
    final s = context.strings;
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
                    context, '${data.todayMeals.length}', s.mealsToday),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _countCard(
                  context,
                  '${data.todaySymptoms.length + data.todayMedications.length}',
                  s.checkIns,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _countCard(
                  context,
                  pantryCount == null ? '-' : '$pantryCount',
                  s.pantryItems,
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
    final s = context.strings;
    final Widget pill;
    if (next == null) {
      pill = const SizedBox.shrink();
    } else if (next.state == DoseState.due) {
      pill = _statusPill(context, s.dueNow, context.tokens.mustard,
          context.tokens.ink);
    } else {
      pill = _statusPill(context, s.onTrack, context.tokens.sage,
          context.tokens.onSage);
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
                    s.nextMed,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    next == null
                        ? s.noneLeftToday
                        : s.timeToday(_time(next.scheduledAt)),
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

  Widget _dueCard(BuildContext context, TodayData data) {
    final theme = Theme.of(context);
    final s = context.strings;
    final doses = data.dueDoses;
    // Zara keeps the meds card company. A severity 3+ symptom today
    // rests her (flare preempts, as everywhere); otherwise she reads
    // the day's dose timing: sad with you while a dose is overdue,
    // settled while all is taken. The dose list stays the record.
    final zaraResting = data.todaySymptoms.any((e) => e.severity >= 3);
    final zaraMedTiming = zaraResting
        ? ZaraMedTiming.none
        : zaraTodayMedTiming(
            doses: doses,
            medicationLogs: data.todayMedications,
            now: DateTime.now(),
          );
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
                // Expanded, not a bare Text + Spacer (found by
                // the due-promotion test, 2026-12-04): at 200
                // percent text on a narrow phone the unwrapped
                // title claimed its full intrinsic width and
                // overflowed the card header. Wrapping is the
                // behaviour every other card header already has.
                Expanded(
                  child: Text(
                    s.medicationsToday,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                ZaraAlive(
                  size: 54,
                  mood: zaraResting ? ZaraMood.rest : ZaraMood.idle,
                  medTiming: zaraMedTiming,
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
                        '${dose.schedule.glutenStatus == MedGlutenStatus.containsGluten ? s.containsGlutenNote() : ''}',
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
                          _snack(s.doseTaken(dose.label));
                        },
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        child: Text(s.takenAction),
                      ),
                      TextButton(
                        onPressed: () async {
                          await widget.repository.logMedication(
                            name: dose.schedule.name,
                            dose: dose.schedule.dose,
                            status: 'skipped',
                          );
                          _snack(s.doseSkipped(dose.label));
                        },
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        child: Text(s.skipAction),
                      ),
                    ] else
                      Text(
                        dose.state == DoseState.taken
                            ? s.takenState
                            : s.skippedState,
                        style: theme.textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
            if (doses.any((dose) => dose.state == DoseState.due)) ...[
              const SizedBox(height: AppSpacing.sm),
              // Bulk mark-taken (owner request, 2026-12-04): one tap
              // logs every dose due so far as taken. Doses already
              // logged taken are never duplicated, and skipped
              // doses stay skipped — the repository enforces both.
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.icon(
                  onPressed: () async {
                    final count =
                        await widget.repository.logAllDueMedicationsTaken();
                    _snack(s.dosesTakenBulk(count));
                  },
                  icon: const Icon(Icons.done_all),
                  label: Text(s.markAllDueTakenAction),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            // Dose by bottle (v17 change set 2): the other way to
            // log a due dose, for when the bottle is in hand.
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        DoseByBottlePage(repository: widget.repository),
                  ),
                ),
                icon: const Icon(Icons.medication_outlined),
                label: Text(s.photoOfBottleAction),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 48),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _scanCard(BuildContext context) {
    final theme = Theme.of(context);
    final s = context.strings;
    return Card(
      color: context.tokens.terracotta,
      child: InkWell(
        borderRadius: BorderRadius.circular(context.tokens.cardRadius),
        onTap: widget.onScan,
        child: Semantics(
          button: true,
          label: s.scanAFood,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Icon(
                  Icons.qr_code_scanner,
                  size: 40,
                  color: context.tokens.onTerracotta,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.scanAFood,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: context.tokens.onTerracotta,
                        ),
                      ),
                      Text(
                        s.scanAFoodBody,
                        style:
                            TextStyle(color: context.tokens.onTerracotta),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right,
                    color: context.tokens.onTerracotta),
              ],
            ),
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

    final s = context.strings;
    return Row(
      children: [
        pill(s.mealWord),
        const SizedBox(width: AppSpacing.sm),
        pill(s.symptomWord),
        const SizedBox(width: AppSpacing.sm),
        pill(s.medWord),
        const SizedBox(width: AppSpacing.sm),
        pill(s.moodWord),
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
          context.strings.patternToWatch,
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

  /// The weekly digest card (v17 change set 3): the last 7 days in
  /// one plain-language breath, structured counts plus the top
  /// pattern, rendered from TodayData.digest (the same digest the
  /// Doctor Report carries).
  Widget _digestCard(BuildContext context, TodayData data) {
    final s = context.strings;
    final theme = Theme.of(context);
    final digest = data.digest;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.summarize_outlined,
                    color: theme.colorScheme.primary),
                const SizedBox(width: AppSpacing.sm),
                Text(s.digestTitle, style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              s.digestCounts(
                digest.symptomCount,
                digest.flareCount,
                digest.mealCount,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              digest.topFinding == null
                  ? s.digestNoPattern
                  : s.digestTopPattern(digest.topFinding!.summary),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _todayEntries(BuildContext context, TodayData data) {
    final s = context.strings;
    final total =
        data.todaySymptoms.length +
        data.todayMeals.length +
        data.todayMedications.length;
    if (total == 0) {
      return Text(s.nothingYet);
    }
    return Column(
      children: [
        for (final e in data.todaySymptoms)
          ListTile(
            leading: e.photoId != null
                ? PhotoThumb(repository: widget.repository, photoId: e.photoId!)
                : const Icon(Icons.healing),
            title: Text('${e.symptom} (${s.severityOf(e.severity)})'),
            subtitle: Text(_time(e.timestamp)),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: s.deleteSymptomEntry,
              onPressed: () => widget.repository.deleteSymptom(e.id),
            ),
          ),
        for (final e in data.todayMeals)
          ListTile(
            leading: e.photoId != null
                ? PhotoThumb(repository: widget.repository, photoId: e.photoId!)
                : const Icon(Icons.restaurant),
            title: Text(
              '${_mealTypeDisplay(context, e.mealType)}: '
              '${e.foods.isEmpty ? s.noFoodsListed : e.foods.join(', ')}',
            ),
            subtitle: Text(
              '${_time(e.timestamp)}'
              '${e.glutenFree ? (s.isSpanish ? ' · sin gluten' : ' · gluten-free') : (s.isSpanish ? ' · con gluten' : ' · not gluten-free')}'
              '${e.ateOut ? (s.isSpanish ? ' · comió fuera' : ' · ate out') : ''}',
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: s.deleteMealEntry,
              onPressed: () => widget.repository.deleteMeal(e.id),
            ),
          ),
        for (final e in data.todayMedications)
          ListTile(
            leading: e.photoId != null
                ? PhotoThumb(repository: widget.repository, photoId: e.photoId!)
                : const Icon(Icons.medication),
            title: Text(e.dose.isEmpty ? e.name : '${e.name} ${e.dose}'),
            subtitle: Text(
              '${_time(e.timestamp)}${e.status == 'skipped' ? ' · ${s.skippedState.toLowerCase()}' : ''}',
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: s.deleteMedicationEntry,
              onPressed: () => widget.repository.deleteMedication(e.id),
            ),
          ),
      ],
    );
  }
}
