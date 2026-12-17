import 'package:flutter/material.dart';

import '../../core/a11y.dart';
import '../../core/database/log_repository.dart';
import '../../core/models/log_entries.dart';
import '../../core/models/product.dart';
import '../../core/patterns/pattern_detector.dart';
import '../../core/photos/photo_thumb.dart';
import '../../core/time_utils.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../../theme/zara_alive.dart';
import '../care/appointment.dart';
import '../care/care_sections.dart';
import '../companion/companion_page.dart';
import '../demo/demo_config.dart';
import '../medications/meds_log_page.dart';
import '../v37/community_lessons_tasks.dart';
import 'today_picks.dart';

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
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            pageBottomInset(context, AppSpacing.lg),
          ),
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
            // The med action card (Tony, 2026-12-06): the first card
            // on Today, directly under the date/greeting header.
            // Compact by design — last-logged time plus a due hint,
            // and a tap opens the dedicated meds log page. The full
            // dose list used to live here; it moved to MedsLogPage.
            _medActionCard(context, data),
            _nextAppointmentCard(context),
            const SizedBox(height: AppSpacing.md),
            if (!data.hasHistory) ...[
              _welcomeCard(context),
              const SizedBox(height: AppSpacing.md),
            ],
            _feelCard(context),
            const SizedBox(height: AppSpacing.md),
            // Tony's UI picks 2026-12-17: big Text/Talk entry,
            // tasks checklist, Question of the Day, week strip.
            TextTalkButtons(
              onText: widget.onQuickLog,
              onTalk: widget.onVoiceLog ?? widget.onQuickLog,
            ),
            const SizedBox(height: AppSpacing.md),
            _todayTasks(context, data),
            const SizedBox(height: AppSpacing.md),
            AddedTasksCard(repository: widget.repository),
            const SizedBox(height: AppSpacing.md),
            QuestionOfDayCard(
              alreadyAnswered: data.todaySymptoms.any(
                (e) => e.symptom == 'Daily note',
              ),
              onSave: (question, answer) async {
                final savedMsg = context.strings.isSpanish
                    ? 'Respuesta guardada'
                    : 'Answer saved';
                await widget.repository.logSymptom(
                  symptom: 'Daily note',
                  severity: 0,
                  notes: '$question\n$answer',
                );
                if (mounted) _snack(savedMsg);
              },
            ),
            const SizedBox(height: AppSpacing.md),
            PacingLessonCard(
              completed: data.todaySymptoms.any(
                (e) => e.notes.contains('Lesson complete'),
              ),
              onComplete: () async {
                await widget.repository.logSymptom(
                  symptom: 'Daily note',
                  severity: 0,
                  notes: 'Lesson complete: Rest Before the Warning Light',
                );
              },
            ),
            const SizedBox(height: AppSpacing.md),
            _weekStrip(context),
            const SizedBox(height: AppSpacing.md),
            TodayGlanceCard(repository: widget.repository),
            const SizedBox(height: AppSpacing.md),
            _scanCard(context),
            const SizedBox(height: AppSpacing.md),
            _countsRow(context, data),
            const SizedBox(height: AppSpacing.lg),
            Text(
              context.strings.quickLog,
              style: Theme.of(context).textTheme.titleMedium,
            ),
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
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerLowest,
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
                    subtitle: Text(formatTime12h(data.lastSymptom!.timestamp)),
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
                                  formatTime12h(v.timestamp),
                                  style: Theme.of(context).textTheme.bodySmall,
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

  /// The med action card (Tony, 2026-12-06): the first card on
  /// Today, directly under the date/greeting header. Compact by
  /// design — the last time meds were logged, plus a due-now hint —
  /// and a tap opens the dedicated meds log page. The full dose
  /// list used to live on this screen (first promoted under the
  /// feel card, then moved above Logged today); it now lives on
  /// [MedsLogPage] and this card is the only meds surface on Today.
  /// The old next-med glance card is gone too: this card covers its
  /// information (due count / next dose time).
  Widget _medActionCard(BuildContext context, TodayData data) {
    final theme = Theme.of(context);
    final s = context.strings;
    final lastLine = medsLastLoggedLine(
      strings: s,
      last: data.lastMedicationLog,
      now: DateTime.now(),
    );
    final dueLine = medsDueHintLine(strings: s, doses: data.dueDoses);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(context.tokens.cardRadius),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => MedsLogPage(repository: widget.repository),
          ),
        ),
        child: Semantics(
          button: true,
          label: s.medsActionTitle,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Icon(Icons.medication, color: theme.colorScheme.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.medsActionTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(lastLine),
                      Text(
                        dueLine,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _todayTasks(BuildContext context, TodayData data) {
    final s = context.strings;
    final es = s.isSpanish;
    final anyToday =
        data.todaySymptoms.isNotEmpty ||
        data.todayMeals.isNotEmpty ||
        data.todayMedications.isNotEmpty;
    final moodDone = data.todaySymptoms.any(
      (e) =>
          e.symptom.toLowerCase().contains('mood') ||
          e.symptom.toLowerCase().contains('anxiety') ||
          e.symptom.toLowerCase().contains('ánimo'),
    );
    return TodayTasksCard(
      tasks: [
        TodayTask(
          title: es ? 'Registro de hoy' : 'Check-in',
          subtitle: es ? '¿Cómo te sientes?' : 'How do you feel?',
          done: anyToday,
          onTap: widget.onFeelCheckIn,
        ),
        TodayTask(
          title: es ? 'Registrar síntomas' : 'Track symptoms',
          subtitle: es ? '¿Qué notas?' : 'What do you notice?',
          done: data.todaySymptoms.any((e) => e.symptom != 'Daily note'),
          onTap: widget.onQuickLog,
        ),
        TodayTask(
          title: es ? 'Pregunta del día' : 'Question of the day',
          subtitle: es ? 'Una respuesta corta' : 'One short answer below',
          done: data.todaySymptoms.any((e) => e.symptom == 'Daily note'),
          onTap: null,
        ),
        TodayTask(
          title: es ? 'Registrar ánimo' : 'Track mood',
          subtitle: es ? '¿Cómo está tu ánimo?' : 'How is your mood?',
          done: moodDone,
          onTap: widget.onQuickLog,
        ),
      ],
    );
  }

  Widget _weekStrip(BuildContext context) {
    return FutureBuilder<List<Object>>(
      future: Future.wait([
        widget.repository.symptoms(),
        widget.repository.meals(),
      ]),
      builder: (context, snapshot) {
        final now = DateTime.now();
        final monday = DateTime(
          now.year,
          now.month,
          now.day,
        ).subtract(Duration(days: now.weekday - 1));
        final logged = <int>{};
        final data = snapshot.data;
        if (data != null) {
          for (final list in data) {
            for (final entry in list as List) {
              final ts = (entry as dynamic).timestamp as DateTime;
              if (!ts.isBefore(monday) &&
                  ts.isBefore(monday.add(const Duration(days: 7)))) {
                logged.add(ts.weekday);
              }
            }
          }
        }
        return WeekStrip(loggedWeekdays: logged, todayWeekday: now.weekday);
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
                          label: Text(
                            context.appLanguage == AppLanguage.spanish
                                ? 'Registrar todo — voz o texto'
                                : 'Log everything — voice or text',
                          ),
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
        final meals = all
            .where((m) => isYesterday(m.timestamp))
            .take(3)
            .toList();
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
              style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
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
                  context,
                  '${data.todayMeals.length}',
                  s.mealsToday,
                ),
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
                        style: TextStyle(color: context.tokens.onTerracotta),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: context.tokens.onTerracotta),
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
    final s = context.strings;
    final es = s.isSpanish;
    Widget tile(String label, String prompt, IconData icon) {
      return Expanded(
        child: Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(context.tokens.cardRadius),
            onTap: widget.onQuickLog,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 72),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 24),
                    const SizedBox(height: 4),
                    Text(
                      label,
                      style: Theme.of(context).textTheme.titleSmall,
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      prompt,
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            tile(
              s.mealWord,
              es ? '¿Qué comiste?' : 'What did you eat?',
              Icons.restaurant_outlined,
            ),
            const SizedBox(width: AppSpacing.sm),
            tile(
              s.symptomWord,
              es ? '¿Cómo te sientes?' : 'How do you feel?',
              Icons.healing_outlined,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            tile(
              s.medWord,
              es ? '¿Qué tomaste?' : 'What did you take?',
              Icons.medication_outlined,
            ),
            const SizedBox(width: AppSpacing.sm),
            tile(
              s.moodWord,
              es ? '¿Cómo está tu ánimo?' : 'How is your mood?',
              Icons.sentiment_satisfied_outlined,
            ),
          ],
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
                Icon(
                  Icons.summarize_outlined,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                // The title was a bare Text in a Row: at 200 percent
                // text on a 360dp viewport it overflowed (same
                // class the due card's title had before 67705df).
                // Expanded lets it wrap instead of overflowing.
                Expanded(
                  child: Text(
                    s.digestTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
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
    final theme = Theme.of(context);
    // The entry timestamps are the small secondary text under each
    // logged entry; the ListTile default renders them in
    // onSurfaceVariant, where they sink. Body text in the full
    // onSurface color keeps them readable at a glance (UI
    // assessment, 2026-12-06).
    final subtitleStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurface,
    );
    final total =
        data.todaySymptoms.length +
        data.todayMeals.length +
        data.todayMedications.length +
        data.todayPains.length +
        data.todayBristols.length;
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
            subtitle: Text(formatTime12h(e.timestamp), style: subtitleStyle),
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
              '${formatTime12h(e.timestamp)}'
              '${e.glutenFree ? (s.isSpanish ? ' · sin gluten' : ' · gluten-free') : (s.isSpanish ? ' · con gluten' : ' · not gluten-free')}'
              '${e.ateOut ? (s.isSpanish ? ' · comió fuera' : ' · ate out') : ''}',
              style: subtitleStyle,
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
              '${formatTime12h(e.timestamp)}${e.status == 'skipped' ? ' · ${s.skippedState.toLowerCase()}' : ''}',
              style: subtitleStyle,
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: s.deleteMedicationEntry,
              onPressed: () => widget.repository.deleteMedication(e.id),
            ),
          ),
        for (final e in data.todayPains)
          ListTile(
            leading: const Icon(Icons.favorite),
            title: Text(s.painLevelLine(e.level)),
            subtitle: Text(
              '${formatTime12h(e.timestamp)} · '
              '${s.painLevelDescription(e.level)}',
              style: subtitleStyle,
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: s.deletePainEntry,
              onPressed: () => widget.repository.deletePain(e.id),
            ),
          ),
        for (final e in data.todayBristols)
          ListTile(
            leading: const Icon(Icons.wc),
            title: Text(s.bristolTypeLine(e.type, e.color)),
            subtitle: Text(
              '${formatTime12h(e.timestamp)} · '
              '${s.bristolTypeDescription(e.type)}',
              style: subtitleStyle,
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: s.deleteBristolEntry,
              onPressed: () => widget.repository.deleteBristol(e.id),
            ),
          ),
      ],
    );
  }

  /// Next upcoming appointment, when one exists (owner request,
  /// 2026-12-09). Absent entirely when there is none: no empty
  /// card taking the fold.
  Widget _nextAppointmentCard(BuildContext context) {
    final s = context.strings;
    final spanish = Localizations.localeOf(context).languageCode == 'es';
    return StreamBuilder<List<Appointment>>(
      stream: widget.repository.watchAppointments(),
      builder: (context, snapshot) {
        final now = DateTime.now();
        final upcoming = [
          for (final a in snapshot.data ?? const <Appointment>[])
            if (a.isUpcoming(now)) a,
        ];
        if (upcoming.isEmpty) return const SizedBox.shrink();
        final a = upcoming.first;
        return Padding(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          child: Card(
            child: ListTile(
              leading: const Icon(Icons.event_outlined),
              title: Text(s.nextAppointmentTitle),
              subtitle: Text(
                [
                  formatAppointmentWhen(s, a.startsAt, spanish: spanish),
                  if (a.title.isNotEmpty) a.title,
                  if (a.providerName.isNotEmpty) a.providerName,
                  if (a.location.isNotEmpty) a.location,
                ].join(' · '),
              ),
            ),
          ),
        );
      },
    );
  }
}
