import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../import/import_medications_photo_page.dart';
import '../import/universal_import_page.dart';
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
    final saved = await showDialog<bool>(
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
                decoration: InputDecoration(labelText: s.medicationNameLabel),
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
                ),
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
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(s.cancelAction),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(s.saveAction),
            ),
          ],
        ),
      ),
    );
    if (saved != true) {
      nameController.dispose();
      doseController.dispose();
      timesController.dispose();
      return;
    }
    final name = nameController.text.trim();
    final dose = doseController.text.trim();
    final times = timesController.text
        .split(',')
        .map((t) => t.trim())
        .where((t) => RegExp(r'^\d{1,2}:\d{2}$').hasMatch(t))
        .map((t) {
          final parts = t.split(':');
          return '${parts[0].padLeft(2, '0')}:${parts[1]}';
        })
        .toList();
    nameController.dispose();
    doseController.dispose();
    timesController.dispose();
    if (name.isEmpty || times.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.scheduleNeedsNameTime)),
      );
      return;
    }
    await widget.repository.addMedicationSchedule(
      name: name,
      dose: dose,
      times: times,
      glutenStatus: glutenStatus,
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
          onPressed: _import,
          icon: const Icon(Icons.upload_file),
          label: Text(s.importFromMychart),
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

  Future<void> _import() async {
    final result = await Navigator.of(context).push<UniversalImportResult>(
      MaterialPageRoute(
        builder: (_) => UniversalImportPage(repository: widget.repository),
      ),
    );
    if (!mounted || result == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.careTeam > 0
              ? context.strings
                  .importedSnack(result.medications, result.careTeam)
              : context.strings
                  .importedMedicationsSnack(result.medications),
        ),
      ),
    );
  }
}
