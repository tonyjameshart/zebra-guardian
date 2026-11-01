import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/patterns/pattern_detector.dart';
import '../../theme.dart';

/// Insights: the on-device pattern detector run over everything in the
/// local store. Findings are candidate patterns for discussion with the
/// care team, never a diagnosis.
class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  late Stream<InsightsData> _stream;

  @override
  void initState() {
    super.initState();
    _stream = widget.repository.watchInsightsData();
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
        if (snapshot.hasError) {
          return Center(
            child: Text('Could not load insights: ${snapshot.error}'),
          );
        }
        final data = snapshot.data;
        if (data == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text('Insights', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Based on ${data.symptomCount} symptoms and '
              '${data.mealCount} meals logged so far.',
            ),
            const SizedBox(height: 16),
            _weekCard(context, data.weekCounts),
            const SizedBox(height: 16),
            if (data.findings.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(
                    data.episodeCount < PatternDetector.minHits
                        ? 'No patterns yet. The detector needs at least '
                              '${PatternDetector.minHits} significant episodes '
                              '(severity 3 or more) before it can look for '
                              'patterns. You have ${data.episodeCount}.'
                        : 'No candidate patterns detected yet. Keep logging; '
                              'patterns usually take about a week of data.',
                  ),
                ),
              )
            else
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
            const SizedBox(height: 16),
            const Text(
              'Patterns are candidates for discussion with your care '
              'team, not a diagnosis.',
            ),
          ],
        );
      },
    );
  }

  /// The last 7 days as a simple bar chart drawn with plain widgets:
  /// one bar per day, height proportional to that day's entry count.
  Widget _weekCard(BuildContext context, List<int> counts) {
    final theme = Theme.of(context);
    final maxCount = counts.fold<int>(0, (a, b) => a > b ? a : b);
    final today = DateTime.now();
    const letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Your last 7 days', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(
              maxCount == 0
                  ? 'Nothing logged in the last week yet.'
                  : 'Entries per day, all types.',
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
