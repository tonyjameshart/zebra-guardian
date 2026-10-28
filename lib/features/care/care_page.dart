import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/patterns/pattern_detector.dart';
import '../evidence/doctor_report.dart';

/// Care: the care team layer. For now: generate the Doctor Report from
/// the local store and read it here. PDF rendering and FHIR R4 export
/// are the next evidence steps.
class CarePage extends StatefulWidget {
  const CarePage({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<CarePage> createState() => _CarePageState();
}

class _CarePageState extends State<CarePage> {
  String? _report;
  bool _busy = false;

  Future<void> _buildReport() async {
    setState(() => _busy = true);
    final symptoms = await widget.repository.symptoms();
    final meals = await widget.repository.meals();
    final findings =
        PatternDetector().detect(symptoms: symptoms, meals: meals);
    final report = buildDoctorReport(
      displayName: 'Me',
      symptoms: symptoms,
      meals: meals,
      findings: findings,
      generatedAt: DateTime.now(),
    );
    if (!mounted) return;
    setState(() {
      _report = report;
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('Care', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        const Text(
          'Your Doctor Report is built on this device from your own '
          'logs. Nothing is uploaded anywhere.',
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _busy ? null : _buildReport,
          child: const Text('Build Doctor Report'),
        ),
        const SizedBox(height: 16),
        if (_report != null)
          SelectableText(
            _report!,
            style: const TextStyle(fontFamily: 'monospace'),
          ),
      ],
    );
  }
}
