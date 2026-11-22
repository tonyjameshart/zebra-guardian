import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../../theme/zara_alive.dart';
import '../../theme/zara_mirror.dart';
import '../import/dose_by_bottle_page.dart';
import '../medications/medication_schedule.dart';
import '../medications/medication_schedules_section.dart';
import '../voice/voice_text_field.dart';
import 'log_flow.dart';
import 'log_shared.dart';

/// Log a medication: name, dose, taken or skipped. One of the four
/// per-type log pages that replaced the single all-in-one LogPage
/// (Tony, 2026-11-07: a page per log type). Writes to the encrypted
/// local store through the repository, exactly as the old page did.
///
/// The dose-by-bottle photo flow opens from here, and the medication
/// schedules section sits below the one-off log form, as both did in
/// the old page's medication area (and on its guided medication
/// step).
class MedicationLogPage extends StatefulWidget {
  const MedicationLogPage({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<MedicationLogPage> createState() => _MedicationLogPageState();
}

class _MedicationLogPageState extends State<MedicationLogPage> {
  final TextEditingController _medNameController = TextEditingController();
  final TextEditingController _medDoseController = TextEditingController();
  final TextEditingController _medNotesController = TextEditingController();
  String _medStatus = 'taken';

  bool _guided = false;

  /// Schedules, to read a taken log against the app's own due
  /// windows for Zara's medication mirror.
  List<MedicationSchedule> _schedules = const [];
  StreamSubscription<List<MedicationSchedule>>? _schedSub;

  /// Zara's latest pill beat on this page (a dose logged as taken).
  ZaraMedEvent? _medEvent;
  int _medStamp = 0;

  @override
  void initState() {
    super.initState();
    loadGuidedMode(widget.repository).then((guided) {
      if (mounted && guided) setState(() => _guided = true);
    });
    _schedSub = widget.repository.watchMedicationSchedules().listen((s) {
      if (mounted) setState(() => _schedules = s);
    });
    // The Save button below enables only once a name exists (the
    // Symptom page's pattern): rebuild as the name changes.
    _medNameController.addListener(_onNameChanged);
  }

  void _onNameChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _schedSub?.cancel();
    _medNameController.removeListener(_onNameChanged);
    _medNameController.dispose();
    _medDoseController.dispose();
    _medNotesController.dispose();
    super.dispose();
  }

  Future<void> _saveMedication() async {
    final name = _medNameController.text.trim();
    if (name.isEmpty) return;
    final status = _medStatus;
    await widget.repository.logMedication(
      name: name,
      dose: _medDoseController.text.trim(),
      status: status,
      notes: _medNotesController.text.trim(),
    );
    if (!mounted) return;
    if (status == 'taken') {
      // Zara takes hers too: a dip to the pill organizer, ending
      // happy when the dose lands inside the app's own due window
      // and relieved when it lands late. Taken is taken; she is
      // never frustrated at the user (see zara_mirror.dart).
      final timing = zaraMedTimingForLog(
        schedules: _schedules,
        name: name,
        takenAt: DateTime.now(),
      );
      setState(() {
        _medEvent = ZaraMedEvent(timing: timing, stamp: ++_medStamp);
      });
    }
    showLogSnack(
      context,
      context.strings.medicationLogged(name, _medStatus == 'taken'),
    );
    _medNameController.clear();
    _medDoseController.clear();
    _medNotesController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.logAMedication)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(24, 24, 24, pageBottomInset(context, 24)),
        children: [
          if (_guided) ...[
            const GuidedStepHeader(step: medicationLogStep),
            const SizedBox(height: 16),
          ],
          Text(s.logAMedication, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Center(
            child: ZaraAlive(
              size: 100,
              medEvent: _medEvent,
              medTiming: _medEvent?.timing ?? ZaraMedTiming.none,
            ),
          ),
          const SizedBox(height: 8),
          VoiceTextField(
            controller: _medNameController,
            labelText: s.medName,
          ),
          VoiceTextField(
            controller: _medDoseController,
            labelText: s.doseOptional,
          ),
          VoiceTextField(
            controller: _medNotesController,
            labelText: s.notesOptional,
            hintText: s.medNotesHint,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: Text(s.takenChip),
                selected: _medStatus == 'taken',
                onSelected: (_) => setState(() => _medStatus = 'taken'),
              ),
              ChoiceChip(
                label: Text(s.skippedChip),
                selected: _medStatus == 'skipped',
                onSelected: (_) => setState(() => _medStatus = 'skipped'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton(
            // Disabled until a medication name exists, like the
            // Symptom page: an enabled Save that silently does
            // nothing is a dead end, worst of all by screen reader
            // (accessibility pass 2026-11-09). The empty check in
            // _saveMedication stays as a backstop.
            onPressed:
                _medNameController.text.trim().isEmpty ? null : _saveMedication,
            style: FilledButton.styleFrom(minimumSize: const Size(0, 56)),
            child: Text(s.logMedicationAction),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    DoseByBottlePage(repository: widget.repository),
              ),
            ),
            icon: const Icon(Icons.medication_outlined),
            label: Text(s.photoOfBottleAction),
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
          ),
          const Divider(height: 48),
          MedicationSchedulesSection(repository: widget.repository),
          if (_guided) ...[
            const SizedBox(height: 24),
            GuidedNavRow(
              step: medicationLogStep,
              repository: widget.repository,
            ),
          ],
        ],
      ),
    );
  }
}
