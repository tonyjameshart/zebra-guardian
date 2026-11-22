import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../import/photo_capture.dart';
import '../import/photo_text.dart';
import '../voice/voice_text_field.dart';
import 'log_flow.dart';
import 'log_shared.dart';
import 'photo_attach_field.dart';
import 'vitals_photo.dart';

/// Log vitals: position, heart rate, blood pressure, plus a
/// cuff-photo prefill. One of the four per-type log pages that
/// replaced the single all-in-one LogPage (Tony, 2026-11-07: a page
/// per log type). Writes to the encrypted local store through the
/// repository, exactly as the old page did.
///
/// Bilingual rule (Tony, 2026-11-04): positions DISPLAY localized
/// but the value saved stays the canonical English name, like the
/// symptom chips.
class VitalsLogPage extends StatefulWidget {
  const VitalsLogPage({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<VitalsLogPage> createState() => _VitalsLogPageState();
}

class _VitalsLogPageState extends State<VitalsLogPage> {
  String _vitalsPosition = 'Sitting';
  final TextEditingController _heartRateController = TextEditingController();
  final TextEditingController _systolicController = TextEditingController();
  final TextEditingController _diastolicController = TextEditingController();
  final TextEditingController _vitalsNotesController =
      TextEditingController();

  /// Attached photo (v17 change set 2), held as bytes until the
  /// entry is saved: a photo is only stored when its entry is.
  Uint8List? _vitalsPhotoBytes;

  bool _guided = false;

  static const List<String> _positions = ['Lying', 'Sitting', 'Standing'];

  @override
  void initState() {
    super.initState();
    loadGuidedMode(widget.repository).then((guided) {
      if (mounted && guided) setState(() => _guided = true);
    });
  }

  @override
  void dispose() {
    _heartRateController.dispose();
    _systolicController.dispose();
    _diastolicController.dispose();
    _vitalsNotesController.dispose();
    super.dispose();
  }

  int? _parseVital(TextEditingController controller) {
    final value = int.tryParse(controller.text.trim());
    if (value == null || value <= 0) return null;
    return value;
  }

  Future<void> _saveVitals() async {
    final heartRate = _parseVital(_heartRateController);
    final systolic = _parseVital(_systolicController);
    final diastolic = _parseVital(_diastolicController);
    if (heartRate == null && systolic == null && diastolic == null) {
      showLogSnack(context, context.strings.enterVitalFirst);
      return;
    }
    await widget.repository.logVitals(
      position: _vitalsPosition,
      heartRate: heartRate,
      systolic: systolic,
      diastolic: diastolic,
      notes: _vitalsNotesController.text.trim(),
      photoId: await storePendingLogPhoto(widget.repository, _vitalsPhotoBytes),
    );
    if (!mounted) return;
    showLogSnack(
      context,
      context.strings.vitalsLogged(
        context.strings.vitalsPositions[_positions.indexOf(_vitalsPosition)],
      ),
    );
    _heartRateController.clear();
    _systolicController.clear();
    _diastolicController.clear();
    _vitalsNotesController.clear();
    setState(() => _vitalsPhotoBytes = null);
  }

  /// Cuff-photo vitals (v17 change set 2): photograph the cuff
  /// display, read it on-device, and prefill the three fields. The
  /// photo attaches to the reading on save; the numbers are the
  /// user's to check first, and a photo that cannot be read says so
  /// instead of prefilling guesses.
  Future<void> _cuffPhoto() async {
    final s = context.strings;
    final photo = await showPhotoSourceSheet(context, s);
    if (photo == null || !mounted) return;
    try {
      final lines = await recognizePhotoLines(
        photo.bytes,
        extension: photo.extension,
      );
      final reading = parseCuffReading(lines);
      if (!mounted) return;
      if (reading.isEmpty) {
        showLogSnack(context, s.photoReadFailed);
        return;
      }
      setState(() {
        if (reading.systolic != null) {
          _systolicController.text = '${reading.systolic}';
        }
        if (reading.diastolic != null) {
          _diastolicController.text = '${reading.diastolic}';
        }
        if (reading.heartRate != null) {
          _heartRateController.text = '${reading.heartRate}';
        }
        _vitalsPhotoBytes = photo.bytes;
      });
      showLogSnack(context, s.cuffPrefillNote);
    } catch (_) {
      if (!mounted) return;
      showLogSnack(context, s.photoReadFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.logVitals)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(24, 24, 24, pageBottomInset(context, 24)),
        children: [
          if (_guided) ...[
            const GuidedStepHeader(step: vitalsLogStep),
            const SizedBox(height: 16),
          ],
          Text(s.logVitals, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(s.vitalsBody),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (var i = 0; i < _positions.length; i++)
                ChoiceChip(
                  label: Text(s.vitalsPositions[i]),
                  selected: _vitalsPosition == _positions[i],
                  onSelected: (_) =>
                      setState(() => _vitalsPosition = _positions[i]),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _heartRateController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: s.heartRate),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _systolicController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: s.systolic),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _diastolicController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: s.diastolic),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          VoiceTextField(
            controller: _vitalsNotesController,
            labelText: s.notesOptional,
            hintText: s.vitalsNotesHint,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _cuffPhoto,
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text(s.cuffPhotoAction),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          PhotoAttachField(
            hasPhoto: _vitalsPhotoBytes != null,
            onPicked: (bytes) => setState(() => _vitalsPhotoBytes = bytes),
            onRemoved: () => setState(() => _vitalsPhotoBytes = null),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _saveVitals,
            style: FilledButton.styleFrom(minimumSize: const Size(0, 56)),
            child: Text(s.logVitalsAction),
          ),
          if (_guided) ...[
            const SizedBox(height: 24),
            GuidedNavRow(step: vitalsLogStep, repository: widget.repository),
          ],
        ],
      ),
    );
  }
}
