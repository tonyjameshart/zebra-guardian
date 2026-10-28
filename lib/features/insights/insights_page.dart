import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/patterns/pattern_detector.dart';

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
  late Future<_InsightsData> _data;

  @override
  void initState() {
    super.initState();
    _data = _load();
  }

  Future<_InsightsData> _load() async {
    final symptoms = await widget.repository.symptoms();
    final meals = await widget.repository.meals();
    final findings =
        PatternDetector().detect(symptoms: symptoms, meals: meals);
    final episodes = symptoms
        .where((s) => s.severity >= PatternDetector.minSeverity)
        .length;
    return _InsightsData(
      findings: findings,
      symptomCount: symptoms.length,
      mealCount: meals.length,
      episodeCount: episodes,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_InsightsData>(
      future: _data,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
              child: Text('Could not load insights: ${snapshot.error}'));
        }
        final data = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text('Insights',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Based on ${data.symptomCount} symptoms and '
              '${data.mealCount} meals logged so far.',
            ),
            const SizedBox(height: 16),
            if (data.findings.isEmpty)
              Text(
                data.episodeCount < PatternDetector.minHits
                    ? 'No patterns yet. The detector needs at least '
                        '${PatternDetector.minHits} significant episodes '
                        '(severity 3 or more) before it can look for '
                        'patterns. You have ${data.episodeCount}.'
                    : 'No candidate patterns detected yet. Keep logging; '
                        'patterns usually take about a week of data.',
              )
            else
              for (final finding in data.findings)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.insights),
                    title: Text(finding.factor),
                    subtitle: Text(finding.summary),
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
}

class _InsightsData {
  const _InsightsData({
    required this.findings,
    required this.symptomCount,
    required this.mealCount,
    required this.episodeCount,
  });

  final List<PatternFinding> findings;
  final int symptomCount;
  final int mealCount;
  final int episodeCount;
}
