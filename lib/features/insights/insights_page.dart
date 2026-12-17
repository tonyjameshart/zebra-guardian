import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/episode.dart';
import '../../core/patterns/episode_summary.dart';
import '../../core/patterns/insights_engine.dart';
import '../../core/patterns/pattern_detector.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../shared/collapsible_section.dart';
import '../v37/assessments_page.dart';
import '../v37/community_lessons_tasks.dart';
import '../v37/insights_widgets.dart';

/// Insights: the on-device pattern detector run over everything in the
/// local store. Findings are candidate patterns for discussion with the
/// care team, never a diagnosis.
class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

/// The evidence pack: trigger correlations, symptom clusters, the
/// exposure confidence score for the latest significant episode, and
/// medication before/after averages. All candidate patterns, in the
/// same careful language as the rest of Insights.
Widget _evidenceSection(BuildContext context, InsightsData data) {
  final correlations = const TriggerCorrelationEngine().correlate(
    symptoms: data.symptoms,
    meals: data.meals,
  );
  final clusters = const SymptomClusterDetector().detect(data.symptoms);
  final exposure = const ExposureConfidenceScorer().latestEpisodeScore(
    symptoms: data.symptoms,
    meals: data.meals,
    historyMatched: data.findings.isNotEmpty,
  );
  final effectiveness = const TreatmentEffectivenessAnalyzer()
      .analyzeMedications(
        symptoms: data.symptoms,
        medications: data.medications,
      );

  if (correlations.isEmpty &&
      clusters.isEmpty &&
      exposure == null &&
      effectiveness.isEmpty) {
    return const SizedBox.shrink();
  }

  Widget line(IconData icon, String title, String body) => Card(
    child: ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title),
      subtitle: Text(body),
    ),
  );

  final s = context.strings;
  return CollapsibleSection(
    title: s.evidencePackTitle,
    storageKey: 'insights-evidence-pack',
    icon: Icons.folder_outlined,
    count: correlations.take(5).length +
        (clusters.isNotEmpty ? 1 : 0) +
        (exposure != null ? 1 : 0) +
        effectiveness.length,
    children: [
      for (final c in correlations.take(5))
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: line(Icons.link, '${c.trigger} (${c.kind})', c.summary),
        ),
      if (clusters.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: line(
            Icons.calendar_month,
            s.symptomClusterTitle,
            s.mostRecentLine(clusters.last.summary),
          ),
        ),
      if (exposure != null)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: line(
            Icons.speed,
            s.episodeConfidenceTitle(exposure.level),
            s.exposureScoreBody(
              exposure.score.toStringAsFixed(2),
              exposure.factors.join(' '),
            ),
          ),
        ),
      for (final e in effectiveness)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: line(Icons.medication, e.name, e.summary),
        ),
    ],
  );
}

class _InsightsPageState extends State<InsightsPage> {
  late Stream<InsightsData> _stream;

  // The Yao episode layer (Q12.6), watched live and shown in its own
  // card below — computed and displayed separately from the
  // background detector's findings, never merged with them.
  StreamSubscription<List<FlareEpisode>>? _episodeSub;
  StreamSubscription<List<EpisodeMedResponse>>? _responseSub;
  List<FlareEpisode> _episodes = const [];
  List<EpisodeMedResponse> _responses = const [];
  bool _yaoActive = false;

  @override
  void initState() {
    super.initState();
    _stream = widget.repository.watchInsightsData();
    final episodeRepo = widget.repository.episodeRepository;
    _episodeSub = episodeRepo.watchEpisodes().listen((episodes) {
      if (mounted) setState(() => _episodes = episodes);
    });
    _responseSub = episodeRepo.watchMedResponses().listen((responses) {
      if (mounted) setState(() => _responses = responses);
    });
    unawaited(_loadYaoActive());
  }

  Future<void> _loadYaoActive() async {
    final profile = await widget.repository.profile();
    final active = await widget.repository.getActivePackSet(profile.packId);
    if (mounted) setState(() => _yaoActive = active.contains('yao'));
  }

  @override
  void dispose() {
    unawaited(_episodeSub?.cancel());
    unawaited(_responseSub?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<InsightsData>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final s = context.strings;
        if (snapshot.hasError) {
          return Center(
            child: Text(s.couldNotLoadInsights('${snapshot.error}')),
          );
        }
        final data = snapshot.data;
        if (data == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          padding: EdgeInsets.fromLTRB(
            24,
            24,
            24,
            pageBottomInset(context, 24),
          ),
          children: [
            Text(
              s.navInsights,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(s.insightsBasedOn(data.symptomCount, data.mealCount)),
            const SizedBox(height: 16),
            _weekCard(context, data.weekCounts),
            const SizedBox(height: 16),
            if (data.findings.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(
                    data.episodeCount < PatternDetector.minHits
                        ? s.noPatternsNeedMore(
                            PatternDetector.minHits,
                            data.episodeCount,
                          )
                        : s.noPatternsKeepLogging,
                  ),
                ),
              )
            else
              CollapsibleSection(
                title: s.isSpanish ? 'Patrones detectados' : 'Pattern findings',
                storageKey: 'insights-findings',
                icon: Icons.insights,
                count: data.findings.length,
                children: [
                  for (final finding in data.findings)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.insights,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  finding.factor,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(finding.summary),
                                // Shown work (v17 change set 4): the
                                // counts and the confidence band, so
                                // the finding never asks to be taken
                                // on faith.
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  '${s.findingEvidenceCounts(finding.hits, finding.episodes, (finding.share * 100).round())} '
                                  '${switch (finding.confidence) {
                                    FindingConfidence.strong => s.confidenceStrong,
                                    FindingConfidence.moderate => s.confidenceModerate,
                                    FindingConfidence.early => s.confidenceEarly,
                                  }}.',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Chip(
                            label: Text(
                              '${finding.hits} of ${finding.episodes}',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                ],
              ),
            const SizedBox(height: 16),
            _evidenceSection(context, data),
            if (_yaoActive) ...[
              const SizedBox(height: 16),
              _episodesCard(
                context,
                summarizeEpisodes(
                  episodes: _episodes,
                  meals: data.meals,
                  responses: _responses,
                ),
              ),
            ],
            // v37 Tony UI picks: customizable widgets, assessments,
            // lesson path, community rules.
            InsightsWidgetsSection(repository: widget.repository),
            for (final entry in <(IconData, String, String, Widget)>[
              (
                Icons.assignment_outlined,
                s.isSpanish ? 'Evaluaciones' : 'Assessments',
                s.isSpanish
                    ? 'WHO-5, PHQ-9, GAD-7 y más'
                    : 'WHO-5, PHQ-9, GAD-7 and more',
                AssessmentsPage(repository: widget.repository),
              ),
              (
                Icons.cloud_outlined,
                s.isSpanish ? 'Camino de lecciones' : 'Lesson path',
                s.isSpanish ? '7 lecciones de ritmo' : '7 pacing lessons',
                LessonPathPage(repository: widget.repository),
              ),
              (
                Icons.people_outline,
                s.isSpanish ? 'Comunidad' : 'Community',
                s.isSpanish ? 'Reglas de bienvenida' : 'Welcome rules',
                CommunityRulesPage(repository: widget.repository),
              ),
            ])
              Card(
                child: ListTile(
                  minTileHeight: 64,
                  leading: Icon(entry.$1),
                  title: Text(entry.$2),
                  subtitle: Text(entry.$3),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(
                    context,
                  ).push(MaterialPageRoute<void>(builder: (_) => entry.$4)),
                ),
              ),
            const SizedBox(height: 16),
            const SizedBox(height: 16),
            Text(s.patternsFooter),
          ],
        );
      },
    );
  }

  /// The episode layer's card: confirmed-episode counts, what was
  /// logged in the 48 hours before episodes, and medication trial
  /// tallies. Plain counts in "preceded" language — this layer never
  /// claims a cause (Q12.6).
  Widget _episodesCard(BuildContext context, EpisodeSummary summary) {
    if (summary.episodeCount == 0) return const SizedBox.shrink();
    final s = context.strings;
    String fmtDays(double v) =>
        v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.date_range,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    s.episodesInsightsTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              s.episodesInsightsCount(summary.episodeCount, summary.openCount),
            ),
            if (summary.meanDurationDays != null)
              Text(s.episodesInsightsMean(fmtDays(summary.meanDurationDays!))),
            if (summary.episodesPrecededByNonGf > 0)
              Text(
                s.episodesInsightsPreceded(
                  s.episodesInsightsFactorNonGf,
                  summary.episodesPrecededByNonGf,
                  summary.episodeCount,
                ),
              ),
            if (summary.episodesPrecededByRestaurant > 0)
              Text(
                s.episodesInsightsPreceded(
                  s.episodesInsightsFactorRestaurant,
                  summary.episodesPrecededByRestaurant,
                  summary.episodeCount,
                ),
              ),
            for (final tally in summary.medTallies.take(3))
              Text(
                s.episodesInsightsMedLine(
                  tally.medicationName,
                  tally.helped,
                  tally.noEffect,
                  tally.worse,
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              s.episodesInsightsNote,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  /// The last 7 days as a simple bar chart drawn with plain widgets:
  /// one bar per day, height proportional to that day's entry count.
  Widget _weekCard(BuildContext context, List<int> counts) {
    final theme = Theme.of(context);
    final s = context.strings;
    final maxCount = counts.fold<int>(0, (a, b) => a > b ? a : b);
    final today = DateTime.now();
    final letters = s.weekdayInitials;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.yourLast7Days, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(
              maxCount == 0 ? s.nothingLoggedWeek : s.entriesPerDay,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < counts.length; i++)
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${counts[i]}', style: theme.textTheme.bodySmall),
                        const SizedBox(height: AppSpacing.xs),
                        Container(
                          height: maxCount == 0
                              ? 6
                              : 6 + (counts[i] / maxCount) * 54,
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            color: i == counts.length - 1
                                ? theme.colorScheme.primary
                                : theme.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          letters[today
                                  .subtract(
                                    Duration(days: counts.length - 1 - i),
                                  )
                                  .weekday -
                              1],
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
