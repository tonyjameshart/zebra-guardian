import 'package:flutter/material.dart';

import '../../core/database/episode_repository.dart';
import '../../core/models/episode.dart';
import '../../core/time_utils.dart';
import '../../l10n/app_language.dart';

/// The medication trial form (Q12.4, Tony, 2026-11-23): the person
/// names a medication, gives the dose as free text ("0.6 mg"), and
/// records their own verdict — helped, no effect, or made it worse —
/// with optional notes. The verdict is the person's report of their
/// experience; the form never judges, recommends, or generalizes.
///
/// With an [episodeId] the trial belongs to that episode; without
/// one it is a standalone trial, which Q12.4 explicitly allows.
class MedResponseForm extends StatefulWidget {
  const MedResponseForm({
    super.key,
    required this.episodeRepository,
    required this.onSaved,
    this.episodeId,
    this.idGenerator,
  });

  final EpisodeRepository episodeRepository;
  final VoidCallback onSaved;
  final String? episodeId;
  final String Function()? idGenerator;

  @override
  State<MedResponseForm> createState() => _MedResponseFormState();
}

class _MedResponseFormState extends State<MedResponseForm> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _doseController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  String? _verdict;
  DateTime _date = DateTime.now();
  bool _showNameError = false;

  @override
  void dispose() {
    _nameController.dispose();
    _doseController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  bool get _canSave =>
      _nameController.text.trim().isNotEmpty && _verdict != null;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (_nameController.text.trim().isEmpty) {
      setState(() => _showNameError = true);
      return;
    }
    if (_verdict == null) return;
    final id =
        widget.idGenerator?.call() ??
        'trial-${DateTime.now().microsecondsSinceEpoch}';
    await widget.episodeRepository.addMedResponse(
      EpisodeMedResponse(
        id: id,
        episodeId: widget.episodeId,
        medicationName: _nameController.text.trim(),
        dose: _doseController.text.trim(),
        verdict: _verdict!,
        notes: _notesController.text.trim(),
        recordedAt: DateTime(_date.year, _date.month, _date.day, 12),
        createdAt: DateTime.now(),
      ),
    );
    if (mounted) widget.onSaved();
  }

  Widget _verdictRow(AppStrings s, String label, String verdict) {
    final selected = _verdict == verdict;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(label),
        selected: selected,
        tileColor: selected
            ? Theme.of(context).colorScheme.primaryContainer
            : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        onTap: () => setState(() => _verdict = verdict),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: s.medTrialName,
              hintText: s.medTrialNameHint,
              errorText: _showNameError ? s.medTrialNameNeeded : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _doseController,
            decoration: InputDecoration(
              labelText: s.medTrialDose,
              hintText: s.medTrialDoseHint,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            s.medTrialVerdict,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          _verdictRow(s, s.medTrialHelped, EpisodeMedResponse.kVerdictHelped),
          _verdictRow(
            s,
            s.medTrialNoEffect,
            EpisodeMedResponse.kVerdictNoEffect,
          ),
          _verdictRow(s, s.medTrialWorse, EpisodeMedResponse.kVerdictWorse),
          const SizedBox(height: 8),
          ListTile(
            title: Text(s.medTrialDate),
            subtitle: Text(formatDateYmd(_date)),
            trailing: const Icon(Icons.calendar_today),
            contentPadding: EdgeInsets.zero,
            onTap: _pickDate,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _notesController,
            decoration: InputDecoration(
              labelText: s.medTrialNotes,
              hintText: s.medTrialNotesHint,
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _canSave ? _save : null,
            child: Text(s.medTrialSave),
          ),
        ],
      ),
    );
  }
}
