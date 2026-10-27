import 'package:flutter/material.dart';

/// Care: the care team layer. Doctor Report, FHIR export, visit prep,
/// and patient-controlled sharing live here.
class CarePage extends StatelessWidget {
  const CarePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Care\n\nDoctor reports and sharing for your care team will live here.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
