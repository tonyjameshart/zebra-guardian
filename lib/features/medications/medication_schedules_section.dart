import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/time_utils.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../import/import_medications_photo_page.dart';
import 'medication_schedule.dart';

/// Medication schedules manager (medication pack): the user's
/// scheduled medications with times of day and a gluten-status flag
/// per medication. The flag is the user's own record of what they
/// verified with the pharmacist or the package; the app does not
/// verify medications.
///
/// The PDF import is the unified MyChart flow (v16 change set 3):
/// medications and care team in one review screen. The pharmacy
/// photo path stays as its own button.
class MedicationSchedulesSection extends StatefulWidget {
  const MedicationSchedulesSection({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<MedicationSchedulesSection> createState() =>
      _MedicationSchedulesSectionState();
}

class _MedicationSchedulesSectionState
    extends State<MedicationSchedulesSection> {
  List<MedicationSchedule> _schedules = const [];
  StreamSubscription<List<MedicationSchedule>>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = widget.repository.watchMedicationSchedules().listen((s) {
      if (mounted) setState(() => _schedules = s);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _add() async {
    final s = context.strings;
    final spanish = context.appLanguage == AppLanguage.spanish;
    final nameController = TextEditingController();
    final doseController = TextEditingController();
    final timesController = TextEditingController();
    var glutenStatus = MedGlutenStatus.notChecked;
    // Validation happens inside the dialog now, with the error on
    // the field at fault (accessibility pass 2026-11-09). The old
    // shape closed the dialog first, reported by SnackBar, and
    // silently dropped any time the regex did not like.
    String? nameError;
    String? timesError;
    final draft = await showDialog<_ScheduleDraft>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(s.addScheduledMedAction),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: s.medicationNameLabel,
                  errorText: nameError,
                ),
                onChanged: (_) {
                  if (nameError != null) {
                    setDialogState(() => nameError = null);
                  }
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: doseController,
                decoration: InputDecoration(
                  labelText: s.doseExampleLabel,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: timesController,
                decoration: InputDecoration(
                  labelText: s.timesOfDayLabel,
                  hintText: '08:00, 20:00',
                  errorText: timesError,
                ),
                onChanged: (_) {
                  if (timesError != null) {
                    setDialogState(() => timesError = null);
                  }
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<MedGlutenStatus>(
                initialValue: glutenStatus,
                decoration: InputDecoration(
                  labelText: s.glutenStatusLabel,
                ),
                items: [
                  for (final status in MedGlutenStatus.values)
                    DropdownMenuItem(
                      value: status,
                      child: Text(status.displayLabel(spanish)),
                    ),
                ],
                onChanged: (value) =>
                    setDialogState(() => glutenStatus = value ?? glutenStatus),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(s.cancelAction),
            ),
            FilledButton(
              onPressed: () {
                final name = nameController.text.trim();
                final entries = timesController.text
                    .split(',')
                    .map((t) => t.trim())
                    .where((t) => t.isNotEmpty)
                    .toList();
                // 24-hour clock only: hours 00-23, minutes 00-59.
                // "25:99" and friends must fail here, at entry, with
                // the field error — never reach storage.
                final timePattern = RegExp(r'^([01]?\d|2[0-3]):[0-5]\d$');
                final invalid = entries
                    .where((t) => !timePattern.hasMatch(t))
                    .toList();
                if (name.isEmpty) {
                  setDialogState(
                    () => nameError = s.scheduleNameRequiredError,
                  );
                  return;
                }
                if (entries.isEmpty) {
                  setDialogState(
                    () => timesError = s.scheduleTimesRequiredError,
                  );
                  return;
                }
                if (invalid.isNotEmpty) {
                  setDialogState(
                    () => timesError =
                        s.scheduleTimeInvalidError(invalid.first),
                  );
                  return;
                }
                final times = entries.map((t) {
                  // Validated by the regex above, so this cannot be null.
                  final parsed = parseHHMM(t)!;
                  return '${parsed.hour.toString().padLeft(2, '0')}:'
                      '${parsed.minute.toString().padLeft(2, '0')}';
                }).toList();
                Navigator.of(dialogContext).pop(
                  _ScheduleDraft(
                    name: name,
                    dose: doseController.text.trim(),
                    times: times,
                    glutenStatus: glutenStatus,
                  ),
                );
              },
              child: Text(s.saveAction),
            ),
          ],
        ),
      ),
    );
    nameController.dispose();
    doseController.dispose();
    timesController.dispose();
    if (draft == null) return;
    await widget.repository.addMedicationSchedule(
      name: draft.name,
      dose: draft.dose,
      times: draft.times,
      glutenStatus: draft.glutenStatus,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = context.strings;
    final spanish = context.appLanguage == AppLanguage.spanish;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.medSchedulesTitle, style: theme.textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.sm),
        Text(s.medSchedulesBody),
        const SizedBox(height: AppSpacing.sm),
        if (_schedules.isEmpty)
          Text(s.noSchedulesYet)
        else
          for (final schedule in _schedules)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.alarm),
              title: Text(
                '${schedule.name}${schedule.dose.isEmpty ? '' : ' ${schedule.dose}'}',
              ),
              subtitle: Text(
                '${schedule.times.join(', ')} · '
                '${schedule.glutenStatus.displayLabel(spanish)}',
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: s.removeScheduleTooltip,
                onPressed: () =>
                    widget.repository.deleteMedicationSchedule(schedule.id),
              ),
            ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          onPressed: _add,
          icon: const Icon(Icons.add),
          label: Text(s.addScheduledMedAction),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          onPressed: _importPhoto,
          icon: const Icon(Icons.photo_camera),
          label: Text(s.importPharmacyPhotoAction),
        ),
      ],
    );
  }

  Future<void> _importPhoto() async {
    final count = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (_) =>
            ImportMedicationsPhotoPage(repository: widget.repository),
      ),
    );
    if (!mounted || count == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.strings.importedMedicationsSnack(count)),
      ),
    );
  }

}

/// What the add-schedule dialog returns when its fields validate:
/// the schedule to store, with times already normalized.
class _ScheduleDraft {
  const _ScheduleDraft({
    required this.name,
    required this.dose,
    required this.times,
    required this.glutenStatus,
  });

  final String name;
  final String dose;
  final List<String> times;
  final MedGlutenStatus glutenStatus;
}
