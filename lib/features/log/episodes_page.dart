import 'package:flutter/material.dart';

import '../../core/database/episode_repository.dart';
import '../../core/models/episode.dart';
import '../../core/patterns/episode_suggester.dart';
import '../../core/time_utils.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import 'episode_detail_page.dart';

/// The Yao Stripe episodes page (Q12.3, Tony, 2026-11-23): episodes
/// are stored records the app suggests from logged symptoms; the
/// user confirms them, fixes their dates, or dismisses them ("not an
/// episode" — a dismissal is a tombstone, so the range is never
/// suggested again). Episodes can also be added by hand.
///
/// Tracking-only: nothing here diagnoses, scores, or explains an
/// episode. The loaders are injected so the page stays testable and
/// the wiring (which symptoms count, where the auto-grouping toggle
/// lives) stays with the integrator.
class EpisodesPage extends StatefulWidget {
  const EpisodesPage({
    super.key,
    required this.episodeRepository,
    required this.loadSymptomTimestamps,
    required this.loadAutoGroup,
    this.packId = 'yao',
    this.idGenerator,
  });

  final EpisodeRepository episodeRepository;

  /// Symptom log timestamps, already filtered to this pack's
  /// vocabulary by the caller.
  final Future<List<DateTime>> Function() loadSymptomTimestamps;

  /// The pack-settings auto-grouping toggle (Q12.3).
  final Future<bool> Function() loadAutoGroup;

  final String packId;
  final String Function()? idGenerator;

  @override
  State<EpisodesPage> createState() => _EpisodesPageState();
}

class _EpisodesPageState extends State<EpisodesPage> {
  bool _loading = true;
  bool _failed = false;
  List<FlareEpisode> _suggested = const [];
  List<FlareEpisode> _confirmed = const [];

  String get _newId =>
      widget.idGenerator?.call() ??
      'ep-${DateTime.now().microsecondsSinceEpoch}';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) setState(() => _loading = true);
    try {
      final timestamps = await widget.loadSymptomTimestamps();
      final autoGroup = await widget.loadAutoGroup();
      await refreshEpisodeSuggestions(
        repo: widget.episodeRepository,
        symptomTimestamps: timestamps,
        autoGroup: autoGroup,
        now: DateTime.now(),
        newId: () => _newId,
        packId: widget.packId,
      );
      final all = await widget.episodeRepository.episodes(
        packId: widget.packId,
      );
      if (!mounted) return;
      setState(() {
        _suggested = all
            .where((e) => e.status == FlareEpisode.kStatusSuggested)
            .toList();
        _confirmed = all
            .where((e) => e.status == FlareEpisode.kStatusConfirmed)
            .toList();
        _failed = false;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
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

  /// Ask for an episode span: a start date, then either an end date
  /// or "still ongoing". Returns (start at 00:00, end at
  /// 23:59:59.999 or null), or null when the user cancels. The
  /// day-boundary convention matches the suggestion engine, so
  /// membership windows behave the same however an episode was made.
  Future<(DateTime, DateTime?)?> _pickSpan({
    required DateTime initialStart,
    DateTime? initialEnd,
  }) async {
    final s = context.strings;
    final pickedStart = await showDatePicker(
      context: context,
      initialDate: initialStart,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (pickedStart == null || !mounted) return null;
    final start = DateTime(
      pickedStart.year,
      pickedStart.month,
      pickedStart.day,
    );
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.episodesStillOngoing),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'cancel'),
            child: Text(s.episodesCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'pickEnd'),
            child: Text(s.episodesPickEndDate),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'ongoing'),
            child: Text(s.episodesStillOngoing),
          ),
        ],
      ),
    );
    if (choice == null || choice == 'cancel' || !mounted) return null;
    if (choice == 'ongoing') return (start, null);
    final pickedEnd = await showDatePicker(
      context: context,
      initialDate: initialEnd ?? start,
      firstDate: start,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (pickedEnd == null) return null;
    return (
      start,
      DateTime(pickedEnd.year, pickedEnd.month, pickedEnd.day, 23, 59, 59, 999),
    );
  }

  Future<void> _confirm(FlareEpisode ep) async {
    await widget.episodeRepository.setEpisodeStatus(
      ep.id,
      FlareEpisode.kStatusConfirmed,
      DateTime.now(),
    );
    await _load();
  }

  Future<void> _dismiss(FlareEpisode ep) async {
    await widget.episodeRepository.setEpisodeStatus(
      ep.id,
      FlareEpisode.kStatusDismissed,
      DateTime.now(),
    );
    await _load();
  }

  Future<void> _fixDates(FlareEpisode ep) async {
    final span = await _pickSpan(
      initialStart: ep.startedAt,
      initialEnd: ep.endedAt,
    );
    if (span == null) return;
    await widget.episodeRepository.upsertEpisode(
      FlareEpisode(
        id: ep.id,
        packId: ep.packId,
        startedAt: span.$1,
        endedAt: span.$2,
        status: FlareEpisode.kStatusConfirmed,
        origin: FlareEpisode.kOriginUser,
        notes: ep.notes,
        createdAt: ep.createdAt,
        updatedAt: DateTime.now(),
      ),
    );
    await _load();
  }

  Future<void> _addEpisode() async {
    final span = await _pickSpan(initialStart: DateTime.now());
    if (span == null) return;
    final now = DateTime.now();
    await widget.episodeRepository.upsertEpisode(
      FlareEpisode(
        id: _newId,
        packId: widget.packId,
        startedAt: span.$1,
        endedAt: span.$2,
        status: FlareEpisode.kStatusConfirmed,
        origin: FlareEpisode.kOriginUser,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await _load();
  }

  Future<void> _openDetail(FlareEpisode ep) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EpisodeDetailPage(
          episodeRepository: widget.episodeRepository,
          episodeId: ep.id,
        ),
      ),
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Scaffold(
      appBar: AppBar(title: Text(s.episodesTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addEpisode,
        icon: const Icon(Icons.add),
        label: Text(s.episodesAdd),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _failed
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(s.episodesLoadError),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _load,
                    child: Text(s.episodesRetry),
                  ),
                ],
              ),
            )
          : _suggested.isEmpty && _confirmed.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(s.episodesEmpty, textAlign: TextAlign.center),
              ),
            )
          : ListView(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                pageBottomInset(context, 24),
              ),
              children: [
                if (_suggested.isNotEmpty) ...[
                  Text(
                    s.episodesSuggestedHeading,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  for (final ep in _suggested) _suggestedCard(s, ep),
                  const SizedBox(height: 16),
                ],
                if (_confirmed.isNotEmpty) ...[
                  Text(
                    s.episodesYoursHeading,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  for (final ep in _confirmed)
                    Card(
                      child: ListTile(
                        title: Text(_rangeLabel(s, ep)),
                        subtitle: Text(_dayCountLabel(s, ep)),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _openDetail(ep),
                      ),
                    ),
                ],
              ],
            ),
    );
  }

  Widget _suggestedCard(AppStrings s, FlareEpisode ep) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _rangeLabel(s, ep),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(_dayCountLabel(s, ep)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton(
                  onPressed: () => _confirm(ep),
                  child: Text(s.episodesConfirm),
                ),
                OutlinedButton(
                  onPressed: () => _fixDates(ep),
                  child: Text(s.episodesFixDates),
                ),
                TextButton(
                  onPressed: () => _dismiss(ep),
                  child: Text(s.episodesNotAnEpisode),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
