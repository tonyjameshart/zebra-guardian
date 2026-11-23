import 'package:flutter/material.dart';

import '../../core/database/episode_repository.dart';
import '../../core/models/episode.dart';
import '../../core/time_utils.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import 'med_responses_section.dart';

/// One episode, up close (Q12.3, Tony, 2026-11-23): its dates, its
/// notes, ending or reopening it, and deleting the grouping when it
/// was created by mistake. Deleting an episode never deletes logged
/// data — the confirm dialog says so in plain words.
///
/// Medication trial responses for this episode arrive in stage C2,
/// in the section marked below.
class EpisodeDetailPage extends StatefulWidget {
  const EpisodeDetailPage({
    super.key,
    required this.episodeRepository,
    required this.episodeId,
  });

  final EpisodeRepository episodeRepository;
  final String episodeId;

  @override
  State<EpisodeDetailPage> createState() => _EpisodeDetailPageState();
}

class _EpisodeDetailPageState extends State<EpisodeDetailPage> {
  FlareEpisode? _episode;
  bool _loading = true;
  bool _notFound = false;
  final TextEditingController _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final ep = await widget.episodeRepository.episodeById(widget.episodeId);
    if (!mounted) return;
    setState(() {
      _episode = ep;
      _notFound = ep == null;
      _loading = false;
      if (ep != null) _notesController.text = ep.notes;
    });
  }

  Future<void> _save(FlareEpisode updated) async {
    await widget.episodeRepository.upsertEpisode(updated);
    await _load();
  }

  FlareEpisode _edited(FlareEpisode ep, {DateTime? endedAt, bool? clearEnd}) {
    return FlareEpisode(
      id: ep.id,
      packId: ep.packId,
      startedAt: ep.startedAt,
      endedAt: clearEnd == true ? null : (endedAt ?? ep.endedAt),
      status: ep.status,
      origin: ep.origin,
      notes: _notesController.text,
      createdAt: ep.createdAt,
      updatedAt: DateTime.now(),
    );
  }

  Future<void> _endEpisode(FlareEpisode ep) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: ep.startedAt,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null) return;
    await _save(
      _edited(
        ep,
        endedAt: DateTime(
          picked.year,
          picked.month,
          picked.day,
          23,
          59,
          59,
          999,
        ),
      ),
    );
  }

  Future<void> _reopen(FlareEpisode ep) async {
    final s = context.strings;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(s.episodesReopenBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.episodesCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.episodesReopen),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _save(_edited(ep, clearEnd: true));
  }

  Future<void> _delete(FlareEpisode ep) async {
    final s = context.strings;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.episodesDeleteTitle),
        content: Text(s.episodesDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.episodesCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.episodesDeleteConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await widget.episodeRepository.deleteEpisode(ep.id);
    if (mounted) Navigator.of(context).pop();
  }

  String _rangeLabel(AppStrings s, FlareEpisode ep) {
    final start = formatDateYmd(ep.startedAt);
    final end = ep.endedAt == null
        ? s.episodesOngoing
        : formatDateYmd(ep.endedAt!);
    return '$start – $end';
  }

  String _dayCountLabel(AppStrings s, FlareEpisode ep) {
    final start = DateTime(
      ep.startedAt.year,
      ep.startedAt.month,
      ep.startedAt.day,
    );
    final rawEnd = ep.endedAt ?? DateTime.now();
    final end = DateTime(rawEnd.year, rawEnd.month, rawEnd.day);
    final days = end.difference(start).inDays + 1;
    return days == 1 ? s.episodesOneDay : '$days ${s.episodesDayCount}';
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final ep = _episode;
    if (_notFound || ep == null) {
      return Scaffold(
        appBar: AppBar(title: Text(s.episodesTitle)),
        body: Center(child: Text(s.episodesNotFound)),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(s.episodesTitle)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, pageBottomInset(context, 24)),
        children: [
          Text(
            _rangeLabel(s, ep),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(_dayCountLabel(s, ep)),
          const SizedBox(height: 24),
          TextField(
            controller: _notesController,
            maxLines: null,
            decoration: InputDecoration(
              hintText: s.episodesNotesHint,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: () => _save(_edited(ep)),
              child: Text(s.episodesSave),
            ),
          ),
          const SizedBox(height: 32),
          MedResponsesSection(
            episodeRepository: widget.episodeRepository,
            episodeId: ep.id,
          ),
          const SizedBox(height: 32),
          if (ep.endedAt == null)
            ElevatedButton(
              onPressed: () => _endEpisode(ep),
              child: Text(s.episodesEndEpisode),
            )
          else
            OutlinedButton(
              onPressed: () => _reopen(ep),
              child: Text(s.episodesReopen),
            ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => _delete(ep),
            child: Text(
              s.episodesDeleteTitle,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
