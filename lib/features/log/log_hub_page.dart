import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../../theme/zebra_mascot.dart';
import '../companion/companion_page.dart';
import '../packs/condition_pack.dart';
import '../v37/medication_hub_page.dart';
import '../v37/symptom_groups_page.dart';
import 'daily_report_page.dart';
import 'episodes_page.dart';
import 'history_page.dart';
import 'log_flow.dart';
import 'log_shared.dart';
import 'med_trial_page.dart';
import 'quick_note_page.dart';
import 'scale_log_sheet.dart';

/// The Log tab: a chooser for the four log types, one dedicated
/// page each (Tony, 2026-11-07: "Instead of one page with each type
/// of log, have a page per log type"). This hub replaced the single
/// all-in-one LogPage; the type pages carry the exact forms, save
/// logic, and repository calls the old sections had.
///
/// The types are listed in the old page's section order (symptom,
/// meal, medication, vitals), which is also the guided order.
///
/// Guided mode (the `guided_mode` setting): the chooser entries are
/// numbered in step order, and each type page shows its "Step X of
/// 4" header plus Back / Next that walk the types in this same
/// order. Tapping any entry here is how a guided user jumps straight
/// to a step, as the old guided step chips allowed. Made for brain
/// fog, fatigue, and bad days: one tap, one focused form.
class LogHubPage extends StatefulWidget {
  const LogHubPage({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<LogHubPage> createState() => _LogHubPageState();
}

class _LogHubPageState extends State<LogHubPage> {
  bool _guided = false;
  bool _yaoActive = false;

  @override
  void initState() {
    super.initState();
    loadGuidedMode(widget.repository).then((guided) {
      if (mounted && guided) setState(() => _guided = true);
    });
    // The Episodes entry shows only while the Yao Stripe is in the
    // active pack set (Q12.3).
    widget.repository.profile().then((profile) async {
      final set = await widget.repository.getActivePackSet(profile.packId);
      if (mounted && set.packIds.contains('yao')) {
        setState(() => _yaoActive = true);
      }
    });
  }

  void _open(int step) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => logTypePage(step, widget.repository),
      ),
    );
  }

  void _openQuickNote() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            QuickNotePage(repository: widget.repository, autoStartVoice: true),
      ),
    );
  }

  void _openEpisodes() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EpisodesPage(
          episodeRepository: widget.repository.episodeRepository,
          // Only symptoms in the Yao vocabulary cluster into Yao
          // episodes; stored symptom values are canonical English.
          loadSymptomTimestamps: () async {
            final entries = await widget.repository.symptoms();
            final vocab = yaoPack.symptomOptions.toSet();
            return [
              for (final e in entries)
                if (vocab.contains(e.symptom)) e.timestamp,
            ];
          },
          loadAutoGroup: () async =>
              await widget.repository.getSetting('yao_episode_auto_group') ==
              'true',
        ),
      ),
    );
  }

  void _openMedTrials() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MedTrialPage(
          episodeRepository: widget.repository.episodeRepository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return ListView(
      padding: EdgeInsets.fromLTRB(24, 24, 24, pageBottomInset(context, 24)),
      children: [
        // Voice log first: the one voice-capture entry for every
        // kind of log (owner amendment, 2026-12-04) — one plain
        // sentence, typed or dictated, parsed into entries of any
        // type with confirm-before-save chips. It is not a log
        // type, so it sits above the four type entries instead of
        // joining their guided order.
        Card(
          child: ListTile(
            leading: const Icon(Icons.mic),
            title: Text(s.quickNoteTitle),
            subtitle: Text(s.quickNoteHint),
            trailing: const Icon(Icons.chevron_right),
            onTap: _openQuickNote,
          ),
        ),
        const SizedBox(height: 12),
        for (var step = 0; step < logTypeCount; step++) ...[
          if (step > 0) const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(logTypeIcon(step)),
              title: Text(
                _guided
                    ? '${step + 1}. ${logTypeTitle(s, step)}'
                    : logTypeTitle(s, step),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _open(step),
            ),
          ),
        ],
        // Pain and Bristol scale cards (2026-12-06): one-tap scale
        // logging — each card's rows are themselves the buttons.
        // Like Quick Note they are not log types, so they sit
        // outside the guided order, below the type entries.
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.favorite),
            title: Text(s.painAction),
            subtitle: Text(s.painHubHint),
            trailing: const Icon(Icons.chevron_right),
            onTap: () =>
                showPainScaleSheet(context, repository: widget.repository),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.wc),
            title: Text(s.bristolAction),
            subtitle: Text(s.bristolHubHint),
            trailing: const Icon(Icons.chevron_right),
            onTap: () =>
                showBristolScaleSheet(context, repository: widget.repository),
          ),
        ),
        // v37 Tony UI picks: symptom groups + medication hub.
        Card(
          child: ListTile(
            minTileHeight: 64,
            leading: const Icon(Icons.group_work_outlined),
            title: Text(
              s.isSpanish
                  ? 'Registrar síntomas por grupo'
                  : 'Log symptoms by group',
            ),
            subtitle: Text(
              s.isSpanish
                  ? 'Grupos listos, fijar, copiar de otro día'
                  : 'Ready-made groups, pin, copy from another day',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    SymptomGroupsPage(repository: widget.repository),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            minTileHeight: 64,
            leading: const Icon(Icons.medication_outlined),
            title: Text(s.isSpanish ? 'Medicación' : 'Medication'),
            subtitle: Text(
              s.isSpanish
                  ? 'Tomadas hoy, constancia, añadir'
                  : 'Taken today, consistency, add',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    MedicationHubPage(repository: widget.repository),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Episodes (Yao Stripe, Q12.3): not a log type, so like
        // Quick Note it sits outside the guided order — below the
        // type entries, and only while the Yao Stripe is active.
        if (_yaoActive) ...[
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.date_range),
              title: Text(s.episodesTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: _openEpisodes,
            ),
          ),
          const SizedBox(height: 12),
          // Standalone medication trials (Q12.4): trials logged
          // outside any episode live here; episode trials live on
          // the episode's own page.
          Card(
            child: ListTile(
              leading: const Icon(Icons.medication),
              title: Text(s.medTrialTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: _openMedTrials,
            ),
          ),
        ],
        // Companion (v34): Zara assistant, sleep, spoons,
        // flare, weather, custom trackers, export/share.
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.pets),
            title: Text(
              context.appLanguage == AppLanguage.spanish
                  ? 'Zara y Compañero'
                  : 'Zara & Companion',
            ),
            subtitle: Text(
              context.appLanguage == AppLanguage.spanish
                  ? 'Sueño, cucharas, brotes, clima y exportación'
                  : 'Sleep, spoons, flare, weather, export',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => CompanionPage(repository: widget.repository),
              ),
            ),
          ),
        ),
        // History (owner direction, 2026-12-09): a named home
        // for viewing and editing previously entered logs —
        // edit-logs in the Daily Report was not findable.
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.history),
            title: Text(s.historyTitle),
            subtitle: Text(s.historyHint),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => HistoryPage(repository: widget.repository),
              ),
            ),
          ),
        ),
        // Footer (UI assessment, 2026-12-06): the hub ends in
        // blank paper on a tall phone. Say what the tab is for
        // and offer the one next action — today's report.
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(child: ZebraMascot(size: 64)),
                const SizedBox(height: AppSpacing.sm),
                Text(s.logHubFooterBody),
                const SizedBox(height: AppSpacing.sm),
                TextButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => DailyReportPage(
                        repository: widget.repository,
                        day: DateTime.now(),
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.fact_check_outlined),
                  label: Text(s.logHubSeeReportAction),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
