import 'package:flutter/material.dart';

import '../../core/database/episode_repository.dart';
import '../../core/models/episode.dart';
import '../../core/time_utils.dart';
import '../../l10n/app_language.dart';
import 'med_response_form.dart';

/// The medication trials list (Q12.4, Tony, 2026-11-23): every trial
/// recorded for one episode, or — with a null [episodeId] — every
/// standalone trial. Renders as a plain section (no nested scroll
/// views) so it can sit inside the episode detail page's list or
/// stand alone on the trials page.
class MedResponsesSection extends StatefulWidget {
  const MedResponsesSection({
    super.key,
    required this.episodeRepository,
    required this.episodeId,
  });

  final EpisodeRepository episodeRepository;
  final String? episodeId;

  @override
  State<MedResponsesSection> createState() => _MedResponsesSectionState();
}

class _MedResponsesSectionState extends State<MedResponsesSection> {
  List<EpisodeMedResponse> _responses = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final responses = await widget.episodeRepository.medResponses(
      episodeId: widget.episodeId,
      standaloneOnly: widget.episodeId == null,
    );
    if (!mounted) return;
    setState(() {
      _responses = responses;
      _loading = false;
    });
  }

  Future<void> _delete(String id) async {
    await widget.episodeRepository.deleteMedResponse(id);
    await _load();
  }

  void _openForm() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: MedResponseForm(
          episodeRepository: widget.episodeRepository,
          episodeId: widget.episodeId,
          onSaved: () {
            Navigator.pop(ctx);
            _load();
          },
        ),
      ),
    );
  }

  String _verdictLabel(AppStrings s, String verdict) {
    return switch (verdict) {
      EpisodeMedResponse.kVerdictHelped => s.medTrialHelped,
      EpisodeMedResponse.kVerdictNoEffect => s.medTrialNoEffect,
      _ => s.medTrialWorse,
    };
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          s.medTrialTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        if (_loading)
          const Center(child: CircularProgressIndicator())
        else if (_responses.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(s.medTrialEmpty),
          )
        else
          for (final r in _responses)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(r.medicationName),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    [
                      _verdictLabel(s, r.verdict),
                      if (r.dose.isNotEmpty) r.dose,
                      formatDateYmd(r.recordedAt),
                    ].join(' · '),
                  ),
                  if (r.notes.isNotEmpty) Text(r.notes),
                ],
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: s.medTrialDelete,
                onPressed: () => _delete(r.id),
              ),
            ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _openForm,
          icon: const Icon(Icons.add),
          label: Text(s.medTrialAdd),
        ),
      ],
    );
  }
}
