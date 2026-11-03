import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../theme.dart';
import 'mychart_medications.dart';
import 'pdf_text.dart';

/// Import medications from a MyChart "Current Medications" PDF: the
/// file is read and parsed entirely on the device (the document
/// never leaves the phone), the user reviews and edits every entry,
/// and only the entries they keep become medication schedules.
class ImportMedicationsPage extends StatefulWidget {
  const ImportMedicationsPage({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<ImportMedicationsPage> createState() => _ImportMedicationsPageState();
}

class _ImportMedicationsPageState extends State<ImportMedicationsPage> {
  List<_ImportRow>? _rows;
  String? _error;
  bool _busy = false;

  Future<void> _pick() async {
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
          _error = 'That file could not be read. Try downloading the '
              'medications PDF from MyChart again.';
        });
        return;
      }
      final lines = await extractPdfLines(bytes);
      final parsed = parseMyChartMedications(lines);
      final existing = (await widget.repository.medicationSchedules())
          .map((s) => s.name.trim().toLowerCase())
          .toSet();
      if (!mounted) return;
      if (parsed.isEmpty) {
        setState(() {
          _busy = false;
          _error = 'No medications were found in that document. This '
              'import reads the "Current Medications" list you can '
              'download as a PDF from MyChart. You can still add '
              'medications by hand.';
        });
        return;
      }
      setState(() {
        _busy = false;
        _rows = [
          for (final med in parsed)
            _ImportRow(
              med: med,
              duplicate: existing.contains(med.name.trim().toLowerCase()),
            ),
        ];
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'The document could not be read ($e). It stays on '
            'your device either way; nothing was sent anywhere.';
      });
    }
  }

  Future<void> _import() async {
    final rows = _rows;
    if (rows == null) return;
    var count = 0;
    for (final row in rows) {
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
      count++;
    }
    if (!mounted) return;
    Navigator.of(context).pop(count);
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows;
    return Scaffold(
      appBar: AppBar(title: const Text('Import medications')),
      body: SafeArea(
        child: rows == null ? _startView(context) : _reviewView(context, rows),
      ),
    );
  }

  Widget _startView(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bring in your medication list from MyChart. Download the '
            '"Current Medications" PDF from your patient portal, then '
            'pick it here. The file is read on this device only, and '
            'you review every entry before anything is saved.',
          ),
          const SizedBox(height: AppSpacing.lg),
          if (_busy)
            const Center(child: CircularProgressIndicator())
          else
            FilledButton.icon(
              onPressed: _pick,
              icon: const Icon(Icons.upload_file),
              label: const Text('Choose the MyChart PDF'),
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

  Widget _reviewView(BuildContext context, List<_ImportRow> rows) {
    final included = rows.where((r) => r.include).length;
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
            'Found ${rows.length} medications. Edit anything that '
            'looks off, uncheck what you do not want, then import. '
            'Times are suggestions from the directions; check them.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: rows.length,
            itemBuilder: (context, i) => _rowCard(context, rows[i]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: FilledButton.icon(
            onPressed: included == 0 ? null : _import,
            icon: const Icon(Icons.download_done),
            label: Text('Import $included medications'),
          ),
        ),
      ],
    );
  }

  Widget _rowCard(BuildContext context, _ImportRow row) {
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
                    decoration: const InputDecoration(
                      labelText: 'Medication name',
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            TextField(
              controller: row.doseController,
              decoration: const InputDecoration(
                labelText: 'Dose / directions',
                isDense: true,
              ),
              maxLines: 2,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: row.timesController,
              decoration: const InputDecoration(
                labelText: 'Times of day',
                hintText: '08:00, 20:00',
                isDense: true,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                if (row.duplicate)
                  const Chip(label: Text('Already in your schedules')),
                if (med.asNeeded) const Chip(label: Text('As needed')),
                if (!med.hasSig)
                  const Chip(label: Text('No directions in document')),
                if (med.alsoKnownAs != null)
                  Chip(label: Text('Also known as ${med.alsoKnownAs}')),
                if (med.genericName != null)
                  Chip(label: Text('Generic: ${med.genericName}')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ImportRow {
  _ImportRow({required this.med, required this.duplicate})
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
}
