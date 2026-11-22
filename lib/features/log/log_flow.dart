import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../l10n/app_language.dart';
import 'meal_log_page.dart';
import 'medication_log_page.dart';
import 'symptom_log_page.dart';
import 'vitals_log_page.dart';

/// The four log types and their canonical order, shared by the Log
/// hub and the guided-mode flow (split out of the old single
/// LogPage, 2026-11-07).
///
/// The order is the old page's section order and the old guided
/// mode's step order: symptom, meal, medication, vitals. The hub
/// lists the types in this order, and guided mode walks them in
/// this order via [GuidedNavRow].
const int logTypeCount = 4;
const int symptomLogStep = 0;
const int mealLogStep = 1;
const int medicationLogStep = 2;
const int vitalsLogStep = 3;

/// The dedicated page for one log type step.
Widget logTypePage(int step, LogRepository repository) {
  switch (step) {
    case symptomLogStep:
      return SymptomLogPage(repository: repository);
    case mealLogStep:
      return MealLogPage(repository: repository);
    case medicationLogStep:
      return MedicationLogPage(repository: repository);
    default:
      return VitalsLogPage(repository: repository);
  }
}

/// The localized chooser/headline title for one log type step.
String logTypeTitle(AppStrings strings, int step) {
  switch (step) {
    case symptomLogStep:
      return strings.logASymptom;
    case mealLogStep:
      return strings.logAMeal;
    case medicationLogStep:
      return strings.logAMedication;
    default:
      return strings.logVitals;
  }
}

/// The hub's icon for one log type step.
IconData logTypeIcon(int step) {
  switch (step) {
    case symptomLogStep:
      return Icons.healing;
    case mealLogStep:
      return Icons.restaurant;
    case medicationLogStep:
      return Icons.medication_outlined;
    default:
      return Icons.monitor_heart_outlined;
  }
}

/// Guided mode header: "Step X of 4", as the old guided page showed
/// above its single active section.
class GuidedStepHeader extends StatelessWidget {
  const GuidedStepHeader({super.key, required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    return Text(
      context.strings.guidedStep(step + 1, logTypeCount),
      style: Theme.of(context).textTheme.bodyMedium,
    );
  }
}

/// Guided mode Back / Next row, as the old guided page showed below
/// its active section (48dp buttons, Back hidden on the first step,
/// Next hidden on the last). Moving between steps replaces the
/// current page, so the system back button still returns to the hub
/// from any step.
class GuidedNavRow extends StatelessWidget {
  const GuidedNavRow({
    super.key,
    required this.step,
    required this.repository,
  });

  final int step;
  final LogRepository repository;

  void _go(BuildContext context, int targetStep) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => logTypePage(targetStep, repository),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Row(
      children: [
        if (step > 0)
          OutlinedButton(
            onPressed: () => _go(context, step - 1),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 48),
            ),
            child: Text(s.guidedBack),
          ),
        const Spacer(),
        if (step < logTypeCount - 1)
          FilledButton(
            onPressed: () => _go(context, step + 1),
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 48),
            ),
            child: Text(s.guidedNext),
          ),
      ],
    );
  }
}
