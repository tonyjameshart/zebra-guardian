import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import 'mychart_care_team.dart';
import 'mychart_medications.dart';
import 'pdf_text.dart';

/// What a completed MyChart import saved (v16 change set 3), handed
/// back to whichever entry point opened the import so it can confirm
/// with a snackbar.
class MyChartImportResult {
  const MyChartImportResult({
    required this.medications,
    required this.careTeam,
  });

  final int medications;
  final int careTeam;
}

/// Import from MyChart (v16 change set 3): one flow for a MyChart
/// printout PDF. The document is read and parsed entirely on the
/// device, medications and care team together, and everything lands
/// on a single review-and-confirm screen ([MyChartReviewView]):
/// rows are editable and uncheckable, duplicates start unchecked,
/// and one Save commits exactly what is still checked.
///
/// This replaces the medications-only PDF import; the pharmacy
/// photo path is unchanged and lives next to it in the Medications
/// area.
class ImportMyChartPage extends StatefulWidget {
  const ImportMyChartPage({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<ImportMyChartPage> createState() => _ImportMyChartPageState();
}

class _ImportMyChartPageState extends State<ImportMyChartPage> {
  List<ParsedMedication>? _meds;
  List<ParsedCareTeamMember>? _team;
  String? _error;
  bool _busy = false;

  Future<void> _pick() async {
    final s = context.strings;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) {
        setState(() => _busy = false);
        return;
      }
      final bytes = result.files.single.bytes;
      if (bytes == null) {
        setState(() {
          _busy = false;
          _error = s.importFileUnreadable;
        });
        return;
      }
      final lines = await extractPdfLines(bytes);
      final meds = parseMyChartMedications(lines);
      final team = parseMyChartCareTeam(lines);
      if (!mounted) return;
      if (meds.isEmpty && team.isEmpty) {
        setState(() {
          _busy = false;
          _error = s.importNothingFound;
        });
        return;
      }
      setState(() {
        _busy = false;
        _meds = meds;
        _team = team;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = s.importReadError('$e');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final meds = _meds;
    return Scaffold(
      appBar: AppBar(
        title: Text(meds == null ? s.importFromMychart : s.importReviewTitle),
      ),
      body: SafeArea(
        child: meds == null
            ? _startView(context)
            : MyChartReviewView(
                repository: widget.repository,
                medications: meds,
                careTeam: _team ?? const [],
                onDone: (result) =>
                    Navigator.of(context).pop(result),
              ),
      ),
    );
  }

  Widget _startView(BuildContext context) {
    final s = context.strings;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.importFromMychartBody),
          const SizedBox(height: AppSpacing.lg),
          if (_busy)
            const Center(child: CircularProgressIndicator())
          else
            FilledButton.icon(
              onPressed: _pick,
              icon: const Icon(Icons.upload_file),
              label: Text(s.chooseMychartPdfAction),
            ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
    );
  }
}

/// The single review-and-confirm screen for a whole MyChart import:
/// parsed medications and care team listed together, each row
/// editable and uncheckable, duplicates against existing app data
/// flagged and defaulted to skip, and one Save that commits
/// everything still checked. No wizard, no per-item saving.
///
/// Standalone so tests can pump it directly with parsed fixtures.
class MyChartReviewView extends StatefulWidget {
  const MyChartReviewView({
    super.key,
    required this.repository,
    required this.medications,
    required this.careTeam,
    required this.onDone,
  });

  final LogRepository repository;
  final List<ParsedMedication> medications;
  final List<ParsedCareTeamMember> careTeam;
  final ValueChanged<MyChartImportResult> onDone;

  @override
  State<MyChartReviewView> createState() => _MyChartReviewViewState();
}

class _MyChartReviewViewState extends State<MyChartReviewView> {
  List<_MedRow>? _medRows;
  List<_TeamRow>? _teamRows;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  Future<void> _prepare() async {
    final existingMeds = (await widget.repository.medicationSchedules())
        .map((s) => s.name.trim().toLowerCase())
        .toSet();
    final existingTeam = (await widget.repository.careTeamMembers())
        .map((m) => m.name.trim().toLowerCase())
        .toSet();
    if (!mounted) return;
    setState(() {
      _medRows = [
        for (final med in widget.medications)
          _MedRow(
            med: med,
            duplicate: existingMeds.contains(med.name.trim().toLowerCase()),
          ),
      ];
      _teamRows = [
        for (final member in widget.careTeam)
          _TeamRow(
            member: member,
            duplicate:
                existingTeam.contains(member.name.trim().toLowerCase()),
          ),
      ];
    });
  }

  @override
  void dispose() {
    for (final row in _medRows ?? const <_MedRow>[]) {
      row.dispose();
    }
    for (final row in _teamRows ?? const <_TeamRow>[]) {
      row.dispose();
    }
    super.dispose();
  }

  int get _includedCount =>
      (_medRows ?? const []).where((r) => r.include).length +
      (_teamRows ?? const []).where((r) => r.include).length;

  Future<void> _save() async {
    setState(() => _saving = true);
    var medCount = 0;
    for (final row in _medRows ?? const <_MedRow>[]) {
      if (!row.include) continue;
      final times = row.timesController.text
          .split(',')
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty)
          .toList();
      await widget.repository.addMedicationSchedule(
        name: row.nameController.text.trim(),
        dose: row.doseController.text.trim(),
        times: times,
      );
      medCount++;
    }
    var teamCount = 0;
    for (final row in _teamRows ?? const <_TeamRow>[]) {
      if (!row.include) continue;
      final name = row.nameController.text.trim();
      if (name.isEmpty) continue;
      await widget.repository.addCareTeamMember(
        name: name,
        role: row.roleController.text.trim(),
        contact: row.contactController.text.trim(),
      );
      teamCount++;
    }
    if (!mounted) return;
    widget.onDone(
      MyChartImportResult(medications: medCount, careTeam: teamCount),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final medRows = _medRows;
    final teamRows = _teamRows;
    if (medRows == null || teamRows == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Text(
            s.importReviewBody,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        Expanded(
          child: ListView(
            children: [
              if (medRows.isNotEmpty) ...[
                _heading(context, s.importMedicationsHeading),
                for (final row in medRows) _medCard(context, row),
              ],
              if (teamRows.isNotEmpty) ...[
                _heading(context, s.importCareTeamHeading),
                for (final row in teamRows) _teamCard(context, row),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: FilledButton.icon(
            onPressed: _saving || _includedCount == 0 ? null : _save,
            icon: const Icon(Icons.download_done),
            label: Text(s.saveImportAction(_includedCount)),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 56)),
          ),
        ),
      ],
    );
  }

  Widget _heading(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }

  Widget _medCard(BuildContext context, _MedRow row) {
    final s = context.strings;
    final med = row.med;
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Checkbox(
                  value: row.include,
                  onChanged: (v) =>
                      setState(() => row.include = v ?? false),
                ),
                Expanded(
                  child: TextField(
                    controller: row.nameController,
                    decoration: InputDecoration(
                      labelText: s.medicationNameLabel,
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            TextField(
              controller: row.doseController,
              decoration: InputDecoration(
                labelText: s.doseDirectionsLabel,
                isDense: true,
              ),
              maxLines: 2,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: row.timesController,
              decoration: InputDecoration(
                labelText: s.timesOfDayLabel,
                hintText: '08:00, 20:00',
                isDense: true,
              ),
            ),
            if (med.prescriber != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                s.prescriberLine(med.prescriber!),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                if (row.duplicate) Chip(label: Text(s.chipAlreadySaved)),
                if (med.asNeeded) Chip(label: Text(s.chipAsNeeded)),
                if (!med.hasSig) Chip(label: Text(s.chipNoDirectionsDoc)),
                if (med.alsoKnownAs != null)
                  Chip(label: Text(s.alsoKnownAsChip(med.alsoKnownAs!))),
                if (med.genericName != null)
                  Chip(label: Text(s.genericChip(med.genericName!))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _teamCard(BuildContext context, _TeamRow row) {
    final s = context.strings;
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Checkbox(
                  value: row.include,
                  onChanged: (v) =>
                      setState(() => row.include = v ?? false),
                ),
                Expanded(
                  child: TextField(
                    controller: row.nameController,
                    decoration: InputDecoration(
                      labelText: s.nameLabel,
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            TextField(
              controller: row.roleController,
              decoration: InputDecoration(
                labelText: s.roleLabel,
                isDense: true,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: row.contactController,
              decoration: InputDecoration(
                labelText: s.contactLabel,
                isDense: true,
              ),
            ),
            if (row.duplicate) ...[
              const SizedBox(height: AppSpacing.sm),
              Chip(label: Text(s.chipAlreadySaved)),
            ],
          ],
        ),
      ),
    );
  }
}

class _MedRow {
  _MedRow({required this.med, required this.duplicate})
      : include = !duplicate,
        nameController = TextEditingController(text: med.name),
        doseController = TextEditingController(text: med.dose),
        timesController = TextEditingController(text: med.times.join(', '));

  final ParsedMedication med;
  final bool duplicate;
  bool include;
  final TextEditingController nameController;
  final TextEditingController doseController;
  final TextEditingController timesController;

  void dispose() {
    nameController.dispose();
    doseController.dispose();
    timesController.dispose();
  }
}

class _TeamRow {
  _TeamRow({required this.member, required this.duplicate})
      : include = !duplicate,
        nameController = TextEditingController(text: member.name),
        roleController = TextEditingController(text: member.role),
        contactController = TextEditingController(text: member.contact);

  final ParsedCareTeamMember member;
  final bool duplicate;
  bool include;
  final TextEditingController nameController;
  final TextEditingController roleController;
  final TextEditingController contactController;

  void dispose() {
    nameController.dispose();
    roleController.dispose();
    contactController.dispose();
  }
}
