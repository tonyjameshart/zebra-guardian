import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/allergy_profile.dart';
import '../../core/models/log_entries.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../../theme/zara_alive.dart';
import '../../theme/zara_mirror.dart';
import '../packs/condition_pack.dart';
import '../voice/voice_text_field.dart';
import 'log_flow.dart';
import 'log_shared.dart';
import 'photo_attach_field.dart';
import 'symptom_log_report_page.dart';

/// Log a symptom: pick from the pack's chips (or type your own),
/// rate severity, add factors, save. One of the four per-type log
/// pages that replaced the single all-in-one LogPage (Tony,
/// 2026-11-07: a page per log type). Writes to the encrypted local
/// store through the repository, exactly as the old page did.
///
/// Custom text rule (Tony, 2026-11-04): no log is a closed list. A
/// symptom that is not in the pack's chips can be typed (or dictated)
/// in the custom symptom field, factors can be added in your own
/// words, and the section carries an optional free-text notes
/// field. Symptoms typed once come back as chips ("logged before"),
/// read from the symptom history, so custom text is a one-time cost.
///
/// Bilingual rule (Tony, 2026-11-04): the page renders in the app
/// language (English / Spanish). Pack symptom chips DISPLAY in
/// Spanish when Spanish is active (the pack carries Spanish labels),
/// but the value saved stays the canonical English name, so pattern
/// detection and reports read one vocabulary. The patient's own
/// words (custom symptoms, factors, notes) are always saved exactly
/// as entered.
class SymptomLogPage extends StatefulWidget {
  const SymptomLogPage({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<SymptomLogPage> createState() => _SymptomLogPageState();
}

class _SymptomLogPageState extends State<SymptomLogPage> {
  String? _symptom;
  int _severity = 3;
  final Set<String> _factors = {};
  final TextEditingController _customSymptomController =
      TextEditingController();
  final TextEditingController _customFactorController = TextEditingController();
  final TextEditingController _symptomNotesController = TextEditingController();
  List<SymptomEntry> _symptomHistory = const [];
  StreamSubscription<List<SymptomEntry>>? _symptomsSub;

  List<WatchedTrigger> _watchedTriggers = const [];
  StreamSubscription<List<WatchedTrigger>>? _watchedSub;

  AllergyProfile _profile = AllergyProfile.defaults();
  StreamSubscription<AllergyProfile>? _profileSub;

  /// The packs toggled on in the real app (T1 active set). Loaded
  /// from settings whenever the profile changes; defaults to the
  /// profile's primary pack until the load lands, so the page never
  /// shows an empty chip row while waiting.
  Set<String> _activePackIds = {'celiac'};

  /// Attached photo (v17 change set 2), held as bytes until the
  /// entry is saved: a photo is only stored when its entry is.
  Uint8List? _symptomPhotoBytes;

  /// Derived keystroke state (v17 change set 3): the page rebuilds
  /// only when this changes, not on every keystroke.
  bool _customSymptomEmpty = true;

  bool _guided = false;

  /// After a severity 3+ symptom is saved, Zara rests here until a
  /// new entry is started: the flare rest state, on the surface the
  /// user is still looking at.
  bool _restAfterSave = false;

  @override
  void initState() {
    super.initState();
    _profileSub = widget.repository.watchProfile().listen((p) {
      if (!mounted) return;
      setState(() {
        _profile = p;
        _activePackIds = {p.packId};
      });
      _refreshActivePacks(p.packId);
    });
    _watchedSub = widget.repository.watchWatchedTriggers().listen((w) {
      if (mounted) setState(() => _watchedTriggers = w);
    });
    _symptomsSub = widget.repository.watchSymptoms().listen((s) {
      if (mounted) setState(() => _symptomHistory = s);
    });
    loadGuidedMode(widget.repository).then((guided) {
      if (mounted && guided) setState(() => _guided = true);
    });
    _refreshActivePacks(_profile.packId);
    // Keystroke-rebuild fix (v17 change set 3): this listener used
    // to setState on EVERY keystroke, rebuilding the whole form per
    // character. The custom symptom text feeds chip selection states
    // and the save button's enabled state through its emptiness, so
    // the page rebuilds only when that derived value actually changes.
    _customSymptomController.addListener(_customSymptomChanged);
  }

  void _customSymptomChanged() {
    final empty = _customSymptomController.text.trim().isEmpty;
    if (empty == _customSymptomEmpty) return;
    _customSymptomEmpty = empty;
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _profileSub?.cancel();
    _watchedSub?.cancel();
    _symptomsSub?.cancel();
    _customSymptomController.dispose();
    _customFactorController.dispose();
    _symptomNotesController.dispose();
    super.dispose();
  }

  /// The symptom that will be saved: the custom text when the user
  /// typed one, otherwise the picked chip. Custom text always wins so
  /// a symptom that is not listed is logged in the user's own words,
  /// never forced into the nearest chip.
  String? get _effectiveSymptom {
    final custom = _customSymptomController.text.trim();
    if (custom.isNotEmpty) return custom;
    return _symptom;
  }

  /// Loads the persisted active-pack set for [primaryPackId] and
  /// applies it if the profile has not moved on meanwhile.
  void _refreshActivePacks(String primaryPackId) {
    widget.repository.getActivePackSet(primaryPackId).then((set) {
      if (!mounted) return;
      if (_profile.packId != primaryPackId) return;
      setState(() => _activePackIds = set.packIds);
    });
  }

  /// The active set, falling back to the primary pack if it is
  /// ever empty (it never should be — the last-pack guard in T3
  /// never stores an empty set).
  Set<String> get _activeIds =>
      _activePackIds.isEmpty ? {_profile.packId} : _activePackIds;

  /// The merged symptom chips: the union of symptom options
  /// across all active packs (T2, scope §4.3).
  List<String> get _mergedSymptoms => mergedSymptomOptions(_activeIds);

  /// Symptoms the user has logged before that are not in the
  /// merged chip list, most recent first. These are the custom
  /// symptoms — and, once packs can toggle off, the symptoms from
  /// a toggled-off pack: they come back as chips so logging one
  /// is a one-time cost and no logged history ever disappears
  /// (scope §4.5).
  List<String> get _previousCustomSymptoms => previousUnlistedSymptoms(
    listedSymptoms: _mergedSymptoms,
    historySymptoms: [
      for (final entry in _symptomHistory)
        // The feeling-well entry has its own button below; it must
        // never come back as a chip that could be re-logged at a
        // real severity.
        if (entry.symptom != kFeelingWellSymptom) entry.symptom,
    ],
  );

  /// One tap logs the good day itself: no pain, no ailments
  /// (owner request, 2026-12-04). Stored as the canonical
  /// [kFeelingWellSymptom] entry at severity 0 ("none"), so the
  /// day shows in history and counts toward logging streaks
  /// without ever reading as a symptom to patterns or reports.
  /// The save confirms with the recorded-entry dialog and a
  /// failure shows its reason (2026-12-04 fix): the old snackbar-
  /// only feedback left "did it save?" unanswerable, and an
  /// unhandled throw left no trace at all.
  Future<void> _saveFeelingWell() async {
    try {
      final entry = await widget.repository.logSymptom(
        symptom: kFeelingWellSymptom,
        severity: 0,
      );
      if (!mounted) return;
      setState(() => _restAfterSave = false);
      await _showSaved([entry]);
    } catch (e) {
      if (!mounted) return;
      await showSymptomSaveErrorDialog(context, '$e');
    }
  }

  /// The recorded-entry confirmation (2026-12-04): shows exactly
  /// what was saved, and offers the day's log report.
  Future<void> _showSaved(List<SymptomEntry> entries) async {
    final viewReport = await showSymptomSavedDialog(context, entries: entries);
    if (viewReport == true && mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => SymptomLogReportPage(
            repository: widget.repository,
            day: entries.first.timestamp,
          ),
        ),
      );
    }
  }

  void _addCustomFactor() {
    final factor = _customFactorController.text.trim();
    if (factor.isEmpty) return;
    setState(() {
      _factors.add(factor);
      _customFactorController.clear();
    });
  }

  Future<void> _saveSymptom() async {
    final symptom = _effectiveSymptom;
    if (symptom == null) return;
    final savedSeverity = _severity;
    final repo = widget.repository;
    final factors = _factors.toList()..sort();
    final extra = _symptomNotesController.text.trim();
    final notes = [
      if (factors.isNotEmpty) 'Factors: ${factors.join(', ')}',
      if (extra.isNotEmpty) extra,
    ].join('; ');
    // The save confirms with the recorded-entry dialog and a
    // failure shows its reason (2026-12-04 fix). Before this, the
    // only feedback was a 4-second snackbar, and any throw — the
    // photo store runs before the insert — dropped the entry
    // silently: no record, no message.
    try {
      final entry = await repo.logSymptom(
        symptom: symptom,
        severity: _severity,
        notes: notes,
        photoId: await storePendingLogPhoto(repo, _symptomPhotoBytes),
      );
      if (!mounted) return;
      setState(() {
        _restAfterSave = savedSeverity >= 3;
        _symptom = null;
        _factors.clear();
        _customSymptomController.clear();
        _symptomNotesController.clear();
        _symptomPhotoBytes = null;
      });
      await _showSaved([entry]);
    } catch (e) {
      if (!mounted) return;
      await showSymptomSaveErrorDialog(context, '$e');
    }
  }

  /// Factor chips for the symptom log: the merged factors of all
  /// active packs plus watched triggers from the active packs'
  /// watchlists, so a watched trigger is one tap to log.
  /// Deduplicated, pack order first. The values here stay
  /// canonical English (they are what gets saved); the chip
  /// labels go through [_factorDisplay], which swaps in the
  /// Spanish labels in Spanish mode (v16 pack-content pass).
  /// A watched trigger shows only while at least one active pack
  /// defines it (T4, scope §4.5); rows from a toggled-off pack
  /// stay stored and reappear when the pack is on again.
  List<String> _factorOptions() {
    final seen = <String>{};
    final options = <String>[];
    for (final factor in mergedFactorOptions(_activeIds)) {
      if (seen.add(factor.toLowerCase())) options.add(factor);
    }
    final activeTriggers = activeWatchlistTriggerNames(_activeIds);
    for (final trigger in _watchedTriggers) {
      if (!activeTriggers.contains(trigger.name.toLowerCase())) continue;
      if (seen.add(trigger.name.toLowerCase())) options.add(trigger.name);
    }
    return options;
  }

  /// Display label for a canonical factor or watched-trigger name:
  /// the Spanish label from the first active pack that defines it
  /// in Spanish mode, the canonical name otherwise (and for
  /// anything no active pack translates, such as the user's own
  /// custom factors, which are not in this list).
  String _factorDisplay(String canonical) {
    if (context.appLanguage != AppLanguage.spanish) return canonical;
    return mergedFactorLabelEs(_activeIds, canonical);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    final spanish = context.appLanguage == AppLanguage.spanish;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.logASymptom),
        actions: [
          // The per-day symptom log report (2026-12-04): what was
          // actually recorded, readable back any time.
          IconButton(
            icon: const Icon(Icons.fact_check_outlined),
            tooltip: s.symptomReportTitle,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SymptomLogReportPage(
                  repository: widget.repository,
                  day: DateTime.now(),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(24, 24, 24, pageBottomInset(context, 24)),
        children: [
          if (_guided) ...[
            const GuidedStepHeader(step: symptomLogStep),
            const SizedBox(height: 16),
          ],
          Text(s.logASymptom, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          // Zara mirrors the pick live: choose a symptom and she
          // feels it with you, at the severity chosen below. After a
          // severity 3+ save she rests. The chips stay the source of
          // truth; she is the redundant, gentler encoding.
          Center(
            child: ZaraAlive(
              size: 110,
              symptoms: {?_effectiveSymptom},
              symptomLabels: [?_effectiveSymptom],
              severity: _severity,
              mood: _restAfterSave && _effectiveSymptom == null
                  ? ZaraMood.rest
                  : ZaraMood.idle,
            ),
          ),
          const SizedBox(height: 8),
          // The good-day log (owner request, 2026-12-04): one tap,
          // no form. Feeling no pain and no ailments is worth
          // recording in its own right — good days are data too.
          FilledButton.icon(
            onPressed: _saveFeelingWell,
            icon: const Icon(Icons.sentiment_very_satisfied),
            label: Text(s.feelingWellAction),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 56)),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final symptom in _mergedSymptoms)
                ChoiceChip(
                  label: Text(
                    spanish
                        ? mergedSymptomLabelEs(_activeIds, symptom)
                        : symptom,
                  ),
                  selected:
                      _symptom == symptom &&
                      _customSymptomController.text.trim().isEmpty,
                  onSelected: (_) => setState(() {
                    _restAfterSave = false;
                    _symptom = symptom;
                    _customSymptomController.clear();
                  }),
                ),
            ],
          ),
          if (_previousCustomSymptoms.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(s.loggedBefore),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final symptom in _previousCustomSymptoms)
                  ChoiceChip(
                    avatar: const Icon(Icons.history, size: 18),
                    label: Text(symptom),
                    selected:
                        _symptom == symptom &&
                        _customSymptomController.text.trim().isEmpty,
                    onSelected: (_) => setState(() {
                      _restAfterSave = false;
                      _symptom = symptom;
                      _customSymptomController.clear();
                    }),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          VoiceTextField(
            controller: _customSymptomController,
            labelText: s.notListedSymptom,
            hintText: s.notListedHint,
          ),
          const SizedBox(height: 4),
          Text(s.typedSymptomNote),
          const SizedBox(height: 12),
          Text(s.factorsLabel),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final factor in _factorOptions())
                FilterChip(
                  label: Text(_factorDisplay(factor)),
                  selected: _factors.contains(factor),
                  onSelected: (selected) => setState(() {
                    if (selected) {
                      _factors.add(factor);
                    } else {
                      _factors.remove(factor);
                    }
                  }),
                ),
              for (final factor in _factors.where(
                (f) => !_factorOptions().contains(f),
              ))
                FilterChip(
                  label: Text(factor),
                  selected: true,
                  onSelected: (selected) => setState(() {
                    if (!selected) _factors.remove(factor);
                  }),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: VoiceTextField(
                  controller: _customFactorController,
                  labelText: s.addYourOwnFactor,
                  hintText: s.addFactorHint,
                  onSubmitted: (_) => _addCustomFactor(),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: _addCustomFactor,
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                child: Text(s.addAction),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(s.severityLabel),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 1; i <= 5; i++)
                ChoiceChip(
                  avatar: Icon(
                    const [
                      Icons.sentiment_very_satisfied,
                      Icons.sentiment_satisfied,
                      Icons.sentiment_neutral,
                      Icons.sentiment_dissatisfied,
                      Icons.sentiment_very_dissatisfied,
                    ][i - 1],
                    size: 18,
                  ),
                  label: Text('$i · ${s.severityWord(i)}'),
                  selected: _severity == i,
                  onSelected: (_) => setState(() => _severity = i),
                ),
            ],
          ),
          const SizedBox(height: 12),
          VoiceTextField(
            controller: _symptomNotesController,
            labelText: s.notesOptional,
            hintText: s.symptomNotesHint,
          ),
          const SizedBox(height: 12),
          PhotoAttachField(
            hasPhoto: _symptomPhotoBytes != null,
            onPicked: (bytes) => setState(() => _symptomPhotoBytes = bytes),
            onRemoved: () => setState(() => _symptomPhotoBytes = null),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _effectiveSymptom == null ? null : _saveSymptom,
            style: FilledButton.styleFrom(minimumSize: const Size(0, 56)),
            child: Text(s.logSymptomAction),
          ),
          if (_guided) ...[
            const SizedBox(height: 24),
            GuidedNavRow(step: symptomLogStep, repository: widget.repository),
          ],
        ],
      ),
    );
  }
}
