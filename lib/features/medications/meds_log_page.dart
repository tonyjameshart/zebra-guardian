import 'package:flutter/material.dart';

import '../../core/a11y.dart';
import '../../core/database/log_repository.dart';
import '../../core/models/log_entries.dart';
import '../../core/time_utils.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../../theme/zara_alive.dart';
import '../../theme/zara_mirror.dart';
import '../import/dose_by_bottle_page.dart';
import '../log/medication_log_page.dart';
import 'medication_schedule.dart';

/// The med action card's "last logged" line, as a pure function of
/// the most recent medication log (or null when none exists) and now.
/// Today shows "today" time when the last log is from today,
/// "yesterday" when it is from yesterday, and a date otherwise.
/// Pure, so it is unit-testable without pumping a widget.
String medsLastLoggedLine({
  required AppStrings strings,
  required MedicationEntry? last,
  required DateTime now,
}) {
  if (last == null) return strings.medsNotLoggedYet;
  final time = formatTime12h(last.timestamp);
  if (dayOf(last.timestamp) == dayOf(now)) {
    return strings.medsLastLoggedToday(time);
  }
  if (dayOf(last.timestamp) == dayOf(now.subtract(const Duration(days: 1)))) {
    return strings.medsLastLoggedYesterday(time);
  }
  final month = strings.months[last.timestamp.month - 1];
  final date = strings.isSpanish
      ? '${last.timestamp.day} de $month'
      : '$month ${last.timestamp.day}';
  return strings.medsLastLoggedDate('$date, $time');
}

/// The med action card's due hint, as a pure function of today's
/// due list. Due doses outrank everything ("2 due now"); with
/// nothing due, the next dose time; with nothing left, all caught
/// up; with no doses at all, no doses scheduled.
String medsDueHintLine({
  required AppStrings strings,
  required List<DueDose> doses,
}) {
  if (doses.isEmpty) return strings.medsNoDosesScheduled;
  final dueCount = doses.where((d) => d.state == DoseState.due).length;
  final upcoming =
      doses.where((d) => d.state == DoseState.upcoming).toList();
  if (dueCount > 0) {
    final due = strings.medsDueNow(dueCount);
    if (upcoming.isEmpty) return due;
    return '$due · ${strings.medsNextDose(formatTime12h(upcoming.first.scheduledAt))}';
  }
  if (upcoming.isNotEmpty) {
    return strings.medsNextDose(
      formatTime12h(upcoming.first.scheduledAt),
    );
  }
  return strings.medsAllCaughtUp;
}

void _snack(BuildContext context, String message) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));
  // SnackBars are easy to miss with TalkBack: speak the outcome
  // too (accessibility pass 2026-11-09).
  announceForScreenReader(context, message);
}

/// Meds & vitamins (Tony, 2026-12-06): the dedicated page for
/// today's doses, opened by tapping the med action card at the top
/// of Today. The full dose list used to live on Today itself; it
/// moved here so the main screen stays short and the list gets a
/// whole screen to itself.
///
/// The model makes no distinction between medications and vitamins:
/// a vitamin is a medication schedule with a vitamin name, and its
/// logs are medication logs. So the list is one "Meds & vitamins"
/// list, not two sections.
class MedsLogPage extends StatelessWidget {
  const MedsLogPage({super.key, required this.repository});

  final LogRepository repository;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Scaffold(
      appBar: AppBar(title: Text(s.medsActionTitle)),
      body: StreamBuilder<TodayData>(
        stream: repository.watchTodayData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                '${s.couldNotLoadToday}: ${snapshot.error}',
              ),
            );
          }
          final data = snapshot.data;
          if (data == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final doses = data.dueDoses;
          if (doses.isEmpty) {
            return ListView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                pageBottomInset(context, AppSpacing.lg),
              ),
              children: [
                Text(
                  s.medsNoDosesToday,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  medsLastLoggedLine(
                    strings: s,
                    last: data.lastMedicationLog,
                    now: DateTime.now(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          MedicationLogPage(repository: repository),
                    ),
                  ),
                  icon: const Icon(Icons.add),
                  label: Text(s.medsAddSchedule),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                ),
              ],
            );
          }
          // Zara keeps the dose list company. A severity 3+ symptom
          // today rests her (flare preempts, as everywhere);
          // otherwise she reads the day's dose timing: sad with you
          // while a dose is overdue, settled while all is taken.
          // (Moved here with the dose list from TodayPage._dueCard.)
          final zaraResting =
              data.todaySymptoms.any((e) => e.severity >= 3);
          final zaraMedTiming = zaraResting
              ? ZaraMedTiming.none
              : zaraTodayMedTiming(
                  doses: doses,
                  medicationLogs: data.todayMedications,
                  now: DateTime.now(),
                );
          return ListView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              pageBottomInset(context, AppSpacing.lg),
            ),
            children: [
              Row(
                children: [
                  Icon(
                    Icons.medication,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      s.medsActionTitle,
                      style: Theme.of(context).textTheme.titleMedium,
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
                  padding:
                      const EdgeInsets.symmetric(vertical: AppSpacing.xs),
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
                            : Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          '${dose.label} · ${formatTime12h(dose.scheduledAt)}'
                          '${dose.schedule.glutenStatus == MedGlutenStatus.containsGluten ? s.containsGlutenNote() : ''}',
                        ),
                      ),
                      if (dose.state == DoseState.due ||
                          dose.state == DoseState.upcoming) ...[
                        TextButton(
                          onPressed: () async {
                            await repository.logMedication(
                              name: dose.schedule.name,
                              dose: dose.schedule.dose,
                              status: 'taken',
                              scheduledFor: dose.scheduledAt,
                            );
                            if (context.mounted) {
                              _snack(context, s.doseTaken(dose.label));
                            }
                          },
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 48),
                          ),
                          child: Text(s.takenAction),
                        ),
                        TextButton(
                          onPressed: () async {
                            await repository.logMedication(
                              name: dose.schedule.name,
                              dose: dose.schedule.dose,
                              status: 'skipped',
                              scheduledFor: dose.scheduledAt,
                            );
                            if (context.mounted) {
                              _snack(context, s.doseSkipped(dose.label));
                            }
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
                          style: Theme.of(context).textTheme.bodySmall,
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
                          await repository.logAllDueMedicationsTaken();
                      if (context.mounted) {
                        _snack(context, s.dosesTakenBulk(count));
                      }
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
                          DoseByBottlePage(repository: repository),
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
          );
        },
      ),
    );
  }
}
