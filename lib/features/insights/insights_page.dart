import 'package:flutter/material.dart';

/// Insights: candidate patterns from the on-device detector, the weekly
/// pattern postcard, and guided experiments.
class InsightsPage extends StatelessWidget {
  const InsightsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Insights\n\nYour patterns will appear here after about a week of logging.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
