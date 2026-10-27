import 'package:flutter/material.dart';

import '../packs/condition_pack.dart';

/// Log: the 10-second logging surface. Symptom, meal, and medication
/// entry live here, preloaded from the active condition pack.
class LogPage extends StatelessWidget {
  const LogPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('Log', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        const Text('Quick symptom log (celiac pack preload):'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final symptom in celiacPack.symptomOptions)
              Chip(label: Text(symptom)),
          ],
        ),
      ],
    );
  }
}
