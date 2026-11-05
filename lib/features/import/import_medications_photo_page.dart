import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import 'mychart_medications.dart';
import 'pharmacy_medications.dart';
import 'photo_capture.dart';
import 'photo_text.dart';

/// Import medications from a photo of a pharmacy printout or
/// information sheet: the photo is read entirely on the device, the
/// entries found are shown for review and editing, and only the
/// entries the user keeps become medication schedules. Pharmacy
/// sheets vary a lot more than portal PDFs, so the wording here
/// promises a starting point, not a perfect read.
class ImportMedicationsPhotoPage extends StatefulWidget {
  const ImportMedicationsPhotoPage({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<ImportMedicationsPhotoPage> createState() =>
      _ImportMedicationsPhotoPageState();
}

class _ImportMedicationsPhotoPageState
    extends State<ImportMedicationsPhotoPage> {
  List<_PhotoRow>? _rows;
  String? _error;
  bool _busy = false;

  Future<void> _pick() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        withData: true,
      );
      if (result == null || result.files.isEmpty) {
        setState(() => _busy = false);
        return;
      }
      final file = result.files.single;
      final bytes = file.bytes;
      if (bytes == null) {
        setState(() {
          _busy = false;
          _error = context.strings.photoSheetUnreadable;
        });
        return;
      }
      await _process(bytes, file.extension ?? 'jpg');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = context.strings.photoReadError('$e');
      });
    }
  }

  /// The camera path into the same processing (v17): the photo
  /// import pages offer the camera directly, not only the gallery.
  Future<void> _pickCamera() async {
    final photo = await takePhoto();
    if (photo == null || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _process(photo.bytes, photo.extension);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = context.strings.photoReadError('$e');
      });
    }
  }

  Future<void> _process(Uint8List bytes, String extension) async {
    try {
      final lines = await recognizePhotoLines(
        bytes,
        extension: extension,
      );
      if (!mounted) return;
      final parsed = parsePharmacyMedications(lines);
      final existing = (await widget.repository.medicationSchedules())
          .map((s) => s.name.trim().toLowerCase())
          .toSet();
      if (!mounted) return;
      if (parsed.isEmpty) {
        setState(() {
          _busy = false;
          _error = context.strings.photoNoMedsFound;
        });
        return;
      }
      setState(() {
        _busy = false;
        _rows = [
          for (final med in parsed)
            _PhotoRow(
              med: med,
              duplicate: existing.contains(med.name.trim().toLowerCase()),
            ),
        ];
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = context.strings.photoReadError('$e');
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
      appBar: AppBar(title: Text(context.strings.importPhotoMedsTitle)),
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
          Text(context.strings.importPhotoMedsBody),
          const SizedBox(height: AppSpacing.lg),
          if (_busy)
            const Center(child: CircularProgressIndicator())
          else ...[
            FilledButton.icon(
              onPressed: _pickCamera,
              icon: const Icon(Icons.photo_camera),
              label: Text(context.strings.takePhotoAction),
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: _pick,
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(context.strings.chooseSheetPhotoAction),
            ),
          ],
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

  Widget _reviewView(BuildContext context, List<_PhotoRow> rows) {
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
            context.strings.importFoundPossibleMeds(rows.length),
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
            label: Text(context.strings.importMedicationsActionCount(included)),
          ),
        ),
      ],
    );
  }

  Widget _rowCard(BuildContext context, _PhotoRow row) {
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
                  onChanged: (v) => setState(() => row.include = v ?? false),
                ),
                Expanded(
                  child: TextField(
                    controller: row.nameController,
                    decoration: InputDecoration(
                      labelText: context.strings.medicationNameLabel,
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            TextField(
              controller: row.doseController,
              decoration: InputDecoration(
                labelText: context.strings.doseDirectionsLabel,
                isDense: true,
              ),
              maxLines: 2,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: row.timesController,
              decoration: InputDecoration(
                labelText: context.strings.timesOfDayLabel,
                hintText: '08:00, 20:00',
                isDense: true,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                if (row.duplicate)
                  Chip(label: Text(context.strings.chipAlreadySaved)),
                if (med.asNeeded)
                  Chip(label: Text(context.strings.chipAsNeeded)),
                if (!med.hasSig)
                  Chip(label: Text(context.strings.chipNoDirectionsPhoto)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoRow {
  _PhotoRow({required this.med, required this.duplicate})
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
