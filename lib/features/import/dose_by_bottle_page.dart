import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/photos/photo_store.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../medications/medication_schedule.dart';
import 'photo_capture.dart';
import 'photo_text.dart';
import 'pill_bottle.dart';
import 'universal_import_page.dart';

/// Dose by bottle (v17 change set 2): show the bottle, log the dose.
/// The label photo is read on-device, the drug name is matched
/// against the user's scheduled medications, and exactly one strong
/// match produces a one-tap confirm: nothing is logged until that
/// tap. No match, an ambiguous match, or a weak parse does NOT
/// guess: it routes into the universal import review with the same
/// OCR lines, where the user can fix and save the medication
/// properly.
///
/// The dose log keeps the bottle photo attached (through the photo
/// store) as evidence of what was taken.
class DoseByBottlePage extends StatefulWidget {
  const DoseByBottlePage({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<DoseByBottlePage> createState() => _DoseByBottlePageState();
}

enum _Phase { intro, reading, confirm, noMatch }

class _DoseByBottlePageState extends State<DoseByBottlePage> {
  _Phase _phase = _Phase.intro;
  MedicationSchedule? _match;
  List<String> _lines = const [];
  Uint8List? _photoBytes;
  bool _saving = false;

  Future<void> _capture() async {
    final s = context.strings;
    final photo = await showPhotoSourceSheet(context, s);
    if (photo == null || !mounted) return;
    setState(() => _phase = _Phase.reading);
    try {
      final lines = await recognizePhotoLines(
        photo.bytes,
        extension: photo.extension,
      );
      final parsed = parsePillBottleLabel(lines);
      final schedules = await widget.repository.medicationSchedules();
      if (!mounted) return;
      final matches = parsed.weak
          ? const <MedicationSchedule>[]
          : matchScheduleByName(parsed.medication.name, schedules);
      setState(() {
        _lines = lines;
        _photoBytes = photo.bytes;
        if (matches.length == 1) {
          _match = matches.single;
          _phase = _Phase.confirm;
        } else {
          _phase = _Phase.noMatch;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _phase = _Phase.noMatch);
    }
  }

  Future<void> _logTaken() async {
    final match = _match;
    if (match == null) return;
    setState(() => _saving = true);
    String? photoId;
    final bytes = _photoBytes;
    if (bytes != null) {
      final stored = await PhotoStore(widget.repository).savePhoto(bytes);
      photoId = stored?.id;
    }
    await widget.repository.logMedication(
      name: match.name,
      dose: match.dose,
      status: 'taken',
      photoId: photoId,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.strings.medicationLogged(match.name, true)),
      ),
    );
    Navigator.of(context).pop();
  }

  void _reviewAsImport() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => UniversalImportPage(
          repository: widget.repository,
          initialSource: ImportSource.pillBottle,
          initialBottleLines: _lines,
          initialBottlePhoto: _photoBytes,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.doseByBottleTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(s.doseByBottleBody),
          const SizedBox(height: AppSpacing.lg),
          switch (_phase) {
            _Phase.intro => FilledButton.icon(
                onPressed: _capture,
                icon: const Icon(Icons.photo_camera_outlined),
                label: Text(s.takePhotoAction),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 48),
                ),
              ),
            _Phase.reading => const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: CircularProgressIndicator(),
                ),
              ),
            _Phase.confirm => Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _match!.name,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        s.doseMatchedBody(_match!.name, _match!.dose),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      FilledButton.icon(
                        onPressed: _saving ? null : _logTaken,
                        icon: const Icon(Icons.check),
                        label: Text(s.logTakenNowAction),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 48),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            _Phase.noMatch => Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.doseNoMatchBody),
                      const SizedBox(height: AppSpacing.md),
                      FilledButton.icon(
                        onPressed: _reviewAsImport,
                        icon: const Icon(Icons.fact_check_outlined),
                        label: Text(s.reviewAsImportAction),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 48),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      OutlinedButton.icon(
                        onPressed: _capture,
                        icon: const Icon(Icons.photo_camera_outlined),
                        label: Text(s.takePhotoAction),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          },
        ],
      ),
    );
  }
}
