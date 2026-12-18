import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/allergy_profile.dart';
import '../../core/models/log_entries.dart';
import '../../core/time_utils.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../../theme/zara_alive.dart';
import '../../theme/zara_mirror.dart';
import '../billing/entitlement.dart' show ActivePackSet;
import '../packs/body_systems.dart';
import '../packs/condition_pack.dart';
import '../shared/collapsible_section.dart';
import '../voice/voice_text_field.dart';
import 'daily_report_page.dart';
import 'last_24_hours_card.dart';
import 'log_flow.dart';
import 'log_result_card.dart';
import 'log_shared.dart';
import 'photo_attach_field.dart';

/// Log symptoms: type to search the pack's symptoms and pick any
/// number of matches (or add your own words), rate each one's
/// severity, add factors, save — every
/// picked symptom becomes its own entry (owner report, 2026-12-04:
/// the old single-pick page silently replaced the previous pick
/// when a second chip was tapped). One of the four per-type log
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
  /// The symptoms picked for this save, each with its own severity
  /// (insertion-ordered: the report lists them in pick order).
  /// Tapping a chip toggles its entry here.
  final Map<String, int> _selected = {};

  /// The severity a newly picked symptom starts at — and the
  /// severity a typed symptom saves at when it is logged straight
  /// from the field without being added to the list first.
  int _severity = 3;
  final Set<String> _factors = {};

  /// Body site + sensation + span (v34): canonical keys,
  /// display localized. Sensation rides in notes as a
  /// 'Sensation: x' factor-style prefix so reports read it
  /// without a schema column of its own.
  String _bodySite = '';
  String _sensation = '';
  double _durationHours = 0;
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

  /// v48 merge: body-system filter inside the picker, plus the
  /// migrated symptom-group state (pins, hidden, renames,
  /// custom groups) so retiring the groups page loses nothing.
  String _bodySystem = 'all';
  String _customGroupId = '';
  bool _showHidden = false;
  Set<String> _legacyPins = {};
  Set<String> _legacyHidden = {};
  Map<String, String> _legacyRenames = {};
  List<Map<String, dynamic>> _customGroups = [];

  /// The day the entries being logged belong to (backfill, Flair
  /// borrow 2026-12-07): today by default, up to 7 days back.
  /// The time of day is the current time, so a backfilled entry
  /// reads as "that day, around now" rather than midnight.
  DateTime _logDay = DateTime.now();

  /// The timestamp for the entries being saved: the chosen day at
  /// the current time of day.
  DateTime get _logTimestamp {
    final now = DateTime.now();
    return DateTime(
      _logDay.year,
      _logDay.month,
      _logDay.day,
      now.hour,
      now.minute,
    );
  }

  String _logDayLabel(AppStrings s) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(_logDay.year, _logDay.month, _logDay.day);
    final date = formatDateYmd(day);
    return day == today ? '$date (${s.logDateToday})' : date;
  }

  Future<void> _pickLogDay() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(_logDay.year, _logDay.month, _logDay.day),
      firstDate: today.subtract(const Duration(days: 7)),
      lastDate: today,
    );
    if (picked == null || !mounted) return;
    setState(() => _logDay = picked);
  }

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
    _loadLegacyGroups();
    // Keystroke-rebuild note: the v17 fix rebuilt only when the
    // field's emptiness flipped, which was enough when the text
    // only fed chip states and the save button. Type-ahead
    // suggestions (2026-12-04) depend on the text itself, so the
    // page rebuilds per keystroke again — the form is small and
    // the suggestions must track every character.
    _customSymptomController.addListener(_customSymptomChanged);
  }

  void _customSymptomChanged() {
    _customSymptomEmpty = _customSymptomController.text.trim().isEmpty;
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

  /// The typed-but-not-yet-added custom symptom, or null. Typed
  /// text no longer replaces the chip picks (multi-select,
  /// 2026-12-04): it is one more symptom — added to the list by
  /// its Add button, or saved straight from the field at the page
  /// severity when the user taps Log symptom directly, so the old
  /// type-and-save flow keeps working.
  String? get _typedSymptom {
    final custom = _customSymptomController.text.trim();
    if (custom.isEmpty || _selected.containsKey(custom)) return null;
    return custom;
  }

  /// Every symptom this save will write: the picks plus a typed
  /// one still sitting in the field.
  List<String> get _pendingSymptoms => [..._selected.keys, ?_typedSymptom];

  /// The severity Zara mirrors: the strongest of the pending
  /// symptoms (a typed one counts at the page severity).
  int get _mirrorSeverity {
    var severity = _selected.values.fold(0, (a, b) => a > b ? a : b);
    if (_typedSymptom != null && _severity > severity) {
      severity = _severity;
    }
    return severity == 0 ? _severity : severity;
  }

  /// Toggles [symptom] in the pick list: a fresh pick starts at
  /// the page severity; tapping a picked chip again removes it.
  void _toggleSymptom(String symptom, bool picked) {
    setState(() {
      _restAfterSave = false;
      if (picked) {
        _selected[symptom] = _severity;
      } else {
        _selected.remove(symptom);
      }
    });
  }

  /// Adds the typed custom symptom to the pick list at the page
  /// severity and clears the field for the next one.
  void _addTypedSymptom() {
    final typed = _customSymptomController.text.trim();
    if (typed.isEmpty) return;
    setState(() {
      _restAfterSave = false;
      _selected[typed] = _severity;
      _customSymptomController.clear();
    });
  }

  /// v48 migration: read the old symptom-groups state once.
  /// Added condition groups switch on the matching Stripe pack
  /// (union only, never removal); pins/hidden/renames/custom
  /// groups carry into this picker. The stored state itself is
  /// left untouched, so nothing is deleted.
  Future<void> _loadLegacyGroups() async {
    final raw = await widget.repository.getSetting('v37_symptom_groups');
    if (raw == null || raw.isEmpty) return;
    Map<String, dynamic> state;
    try {
      final v = jsonDecode(raw);
      if (v is! Map) return;
      state = Map<String, dynamic>.from(v);
    } catch (_) {
      return;
    }
    final added = {for (final e in (state['added'] as List? ?? [])) '$e'};
    if (!mounted) return;
    setState(() {
      _legacyPins = {for (final e in (state['pins'] as List? ?? [])) '$e'};
      _legacyHidden = {for (final e in (state['hidden'] as List? ?? [])) '$e'};
      _legacyRenames = {
        for (final e in (state['renames'] as Map? ?? {}).entries)
          '${e.key}': '${e.value}',
      };
      _customGroups = [
        for (final e in (state['custom'] as List? ?? []))
          Map<String, dynamic>.from(e as Map),
      ];
    });
    final migrated = migratedActivePackIds(_activeIds, added);
    if (migrated.length != _activeIds.length) {
      await widget.repository.setActivePackSet(
        ActivePackSet(packIds: migrated),
      );
      if (mounted) setState(() => _activePackIds = migrated);
    }
  }

  /// Browse list for the body-system / custom-group filter:
  /// active Stripe pack symptoms (pins first), hidden excluded
  /// unless shown, renames applied at display time.
  List<String> get _browseSymptoms {
    List<String> base;
    if (_customGroupId.isNotEmpty) {
      final g = _customGroups.where((c) => '${c['id']}' == _customGroupId);
      base = g.isEmpty
          ? []
          : [for (final e in (g.first['symptoms'] as List? ?? [])) '$e'];
    } else {
      base = filterByBodySystem(_mergedSymptoms, _bodySystem);
    }
    final visible = _showHidden
        ? base
        : base.where((s) => !_legacyHidden.contains(s)).toList();
    return [
      ...visible.where(_legacyPins.contains),
      ...visible.where((s) => !_legacyPins.contains(s)),
    ];
  }

  String _browseDisplay(String canonical, bool spanish) =>
      _legacyRenames[canonical] ??
      (spanish ? mergedSymptomLabelEs(_activeIds, canonical) : canonical);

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

  /// Type-ahead matches for the symptom search field (owner
  /// spec, 2026-12-04): picking is type-and-pick from matching
  /// results, not a listing of every symptom. Matches come from
  /// the pack vocabulary and the user's own logged-before list,
  /// excluding what is already picked; the typed text is matched
  /// against the English name and, in Spanish, the Spanish label.
  List<String> get _suggestions {
    final query = _customSymptomController.text.trim().toLowerCase();
    if (query.isEmpty) return const [];
    final spanish = context.appLanguage == AppLanguage.spanish;
    final seen = <String>{};
    final out = <String>[];
    for (final name in [..._mergedSymptoms, ..._previousCustomSymptoms]) {
      if (_selected.containsKey(name)) continue;
      final label = spanish ? mergedSymptomLabelEs(_activeIds, name) : name;
      if (!name.toLowerCase().contains(query) &&
          !label.toLowerCase().contains(query)) {
        continue;
      }
      if (seen.add(name.toLowerCase())) out.add(name);
      if (out.length >= 8) break;
    }
    return out;
  }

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
        at: _logTimestamp,
      );
      if (!mounted) return;
      setState(() => _restAfterSave = false);
      await _showSaved([entry]);
    } catch (e) {
      if (!mounted) return;
      await showSymptomSaveErrorDialog(context, '$e');
    }
  }

  /// The post-save landing (owner spec, 2026-12-04): every save
  /// pops up the log result card, where exactly what was
  /// recorded can be reviewed, corrected, or removed. The
  /// per-day report stays one tap away in the app bar.
  Future<void> _showSaved(List<SymptomEntry> entries) async {
    await showLogResultCard(
      context,
      repository: widget.repository,
      symptoms: entries,
    );
    // Verification step (owner clarification, 2026-12-09): the
    // last 24 hours, editable, so accuracy can be checked and
    // changed right after logging.
    if (!mounted) return;
    await showLast24Verification(context, repository: widget.repository);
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
    // Every pending symptom becomes its own entry at its own
    // severity (multi-select, 2026-12-04); factors, notes and the
    // photo are the session's and ride on each entry, the way the
    // flare check-in shares its note across its entries.
    final picks = <({String symptom, int severity})>[
      for (final e in _selected.entries) (symptom: e.key, severity: e.value),
      if (_typedSymptom != null) (symptom: _typedSymptom!, severity: _severity),
    ];
    if (picks.isEmpty) return;
    final repo = widget.repository;
    final factors = _factors.toList()..sort();
    final extra = _symptomNotesController.text.trim();
    final notes = [
      if (factors.isNotEmpty) 'Factors: ${factors.join(', ')}',
      if (_sensation.isNotEmpty) 'Sensation: $_sensation',
      if (extra.isNotEmpty) extra,
    ].join('; ');
    // The save confirms with the recorded-entry dialog and a
    // failure shows its reason (2026-12-04 fix). Before this, the
    // only feedback was a 4-second snackbar, and any throw — the
    // photo store runs before the insert — dropped the entry
    // silently: no record, no message.
    try {
      final photoId = await storePendingLogPhoto(repo, _symptomPhotoBytes);
      final entries = <SymptomEntry>[];
      for (final pick in picks) {
        entries.add(
          await repo.logSymptom(
            symptom: pick.symptom,
            severity: pick.severity,
            notes: notes,
            photoId: photoId,
            at: _logTimestamp,
            bodySite: _bodySite,
            startedAt: _durationHours > 0
                ? _logTimestamp.subtract(
                    Duration(minutes: (_durationHours * 60).round()),
                  )
                : null,
            endedAt: _durationHours > 0 ? _logTimestamp : null,
          ),
        );
      }
      if (!mounted) return;
      setState(() {
        _restAfterSave = entries.any((e) => e.severity >= 3);
        _selected.clear();
        _factors.clear();
        _customSymptomController.clear();
        _symptomNotesController.clear();
        _symptomPhotoBytes = null;
      });
      await _showSaved(entries);
    } catch (e) {
      if (!mounted) return;
      await showSymptomSaveErrorDialog(context, '$e');
    }
  }

  /// Display label for a picked symptom: the Spanish pack label in
  /// Spanish mode for listed symptoms; the user's own words as-is
  /// for anything unlisted (the merged-label lookup falls back to
  /// the canonical name).
  String _symptomDisplay(String canonical) {
    if (context.appLanguage != AppLanguage.spanish) return canonical;
    return mergedSymptomLabelEs(_activeIds, canonical);
  }

  /// One picked symptom in the to-log list: its name, a remove
  /// button, and its own severity chips — each pick saves as its
  /// own entry at its own severity (multi-select, 2026-12-04).
  Widget _selectedSymptomRow(String symptom, int severity) {
    final s = context.strings;
    return Padding(
      key: ValueKey('selected-symptom-$symptom'),
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(_symptomDisplay(symptom))),
              IconButton(
                icon: const Icon(Icons.close),
                tooltip: s.removeAction,
                onPressed: () => _toggleSymptom(symptom, false),
              ),
            ],
          ),
          severityChipScope(
            context,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 1; i <= 5; i++)
                  ChoiceChip(
                    label: Text('$i · ${s.severityWord(i)}'),
                    selected: severity == i,
                    onSelected: (_) => setState(() => _selected[symptom] = i),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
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
            tooltip: s.dailyReportTitle,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => DailyReportPage(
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
          // What is already on the record (owner direction,
          // 2026-12-09), before adding more.
          Last24HoursCard(repository: widget.repository),
          const SizedBox(height: 16),
          if (_guided) ...[
            const GuidedStepHeader(step: symptomLogStep),
            const SizedBox(height: 16),
          ],
          // First-screenful reclaim (product/UX audit, 2026-12-04):
          // the duplicated 'Log a symptom' heading (app bar + H1)
          // is gone, and Zara is sized down on this form surface
          // only — she still mirrors the pick live, but severity
          // and save no longer start a full scroll away on the
          // app's most-used form. She keeps her full size on the
          // surfaces where she is the content, not the chrome.
          // Zara mirrors the pick live: choose a symptom and she
          // feels it with you, at the severity chosen below. After a
          // severity 3+ save she rests. The chips stay the source of
          // truth; she is the redundant, gentler encoding.
          Center(
            child: ZaraAlive(
              size: 64,
              symptoms: _pendingSymptoms.toSet(),
              symptomLabels: _pendingSymptoms,
              severity: _mirrorSeverity,
              mood: _restAfterSave && _pendingSymptoms.isEmpty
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
          // Backfill (Flair borrow, 2026-12-07): a missed day can
          // be logged up to 7 days back. The row sits above the
          // picker so the day is chosen before the symptoms.
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: _pickLogDay,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text('${s.logDateLabel}: ${_logDayLabel(s)}'),
            ),
          ),
          const SizedBox(height: 16),
          // Symptom picking is type-ahead (owner spec,
          // 2026-12-04): type, then pick from the matching
          // results below the field. The full vocabulary is no
          // longer listed up front; a symptom that matches
          // nothing can still be added in the user's own words
          // with Add (or Enter), exactly as before.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: VoiceTextField(
                  controller: _customSymptomController,
                  labelText: s.symptomSearchLabel,
                  hintText: s.notListedHint,
                  onSubmitted: (_) => _addTypedSymptom(),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: _customSymptomEmpty ? null : _addTypedSymptom,
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  // Disabled-state contrast (product/UX audit,
                  // 2026-12-04): the framework default disabled
                  // foreground (onSurface at 38%) falls under the
                  // app's own AA floor on paper, at the exact
                  // moment a fogged user is deciding whether they
                  // can proceed. onSurfaceVariant is the theme's
                  // AA-verified secondary text color on paper.
                  // The enabled state is untouched.
                  disabledForegroundColor: theme.colorScheme.onSurfaceVariant,
                ),
                child: Text(s.addAction),
              ),
            ],
          ),
          if (_suggestions.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final symptom in _suggestions)
                  ChoiceChip(
                    label: Text(
                      spanish
                          ? mergedSymptomLabelEs(_activeIds, symptom)
                          : symptom,
                    ),
                    selected: false,
                    onSelected: (_) {
                      _toggleSymptom(symptom, true);
                      _customSymptomController.clear();
                    },
                  ),
              ],
            ),
          ],
          if (_customSymptomEmpty && _previousCustomSymptoms.isNotEmpty) ...[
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
                    selected: _selected.containsKey(symptom),
                    onSelected: (picked) => _toggleSymptom(symptom, picked),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 4),
          Text(s.typedSymptomNote),
          const SizedBox(height: 12),
          // v48: Stripe packs are the only pack/group surface.
          // Browse the active packs by body system (or a migrated
          // custom group) right here in the picker.
          CollapsibleSection(
            title: spanish
                ? 'Explorar por sistema del cuerpo'
                : 'Browse by body system',
            storageKey: 'symptom-body-system',
            icon: Icons.accessibility_new_outlined,
            children: [
              Text(
                spanish
                    ? 'Tus paquetes Stripe activos, filtrados por '
                          'sistema. Tus grupos, fijados y nombres '
                          'anteriores se conservaron aquí.'
                    : 'Your active Stripe packs, filtered by body '
                          'system. Your earlier groups, pins and '
                          'renames were kept here.',
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final system in kBodySystems)
                    ChoiceChip(
                      label: Text(system.name(spanish)),
                      selected:
                          _customGroupId.isEmpty && _bodySystem == system.id,
                      onSelected: (_) => setState(() {
                        _bodySystem = system.id;
                        _customGroupId = '';
                      }),
                    ),
                  for (final c in _customGroups)
                    ChoiceChip(
                      avatar: const Icon(Icons.group_work_outlined, size: 18),
                      label: Text('${c['name']}'),
                      selected: _customGroupId == '${c['id']}',
                      onSelected: (_) =>
                          setState(() => _customGroupId = '${c['id']}'),
                    ),
                  if (_legacyHidden.isNotEmpty)
                    ActionChip(
                      label: Text(
                        _showHidden
                            ? (spanish ? 'Ocultar ocultos' : 'Hide hidden')
                            : (spanish
                                  ? 'Mostrar ocultos (${_legacyHidden.length})'
                                  : 'Show hidden (${_legacyHidden.length})'),
                      ),
                      onPressed: () =>
                          setState(() => _showHidden = !_showHidden),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final symptom in _browseSymptoms)
                    ChoiceChip(
                      avatar: _legacyPins.contains(symptom)
                          ? const Icon(Icons.push_pin, size: 16)
                          : null,
                      label: Text(_browseDisplay(symptom, spanish)),
                      selected: _selected.containsKey(symptom),
                      onSelected: (picked) => _toggleSymptom(symptom, picked),
                    ),
                ],
              ),
              if (_browseSymptoms.isEmpty)
                Text(
                  spanish
                      ? 'Sin síntomas en este sistema en tus paquetes activos.'
                      : 'No symptoms in this system in your active packs.',
                ),
            ],
          ),
          if (_selected.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(s.selectedSymptomsLabel, style: theme.textTheme.titleMedium),
            for (final pick in _selected.entries)
              _selectedSymptomRow(pick.key, pick.value),
          ],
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
          severityChipScope(
            context,
            child: Wrap(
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
          ),
          const SizedBox(height: 12),
          Text(
            context.appLanguage == AppLanguage.spanish
                ? 'Zona del cuerpo (opcional)'
                : 'Body site (optional)',
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final site in kBodySiteKeys)
                ChoiceChip(
                  label: Text(bodySiteLabel(site, context.appLanguage)),
                  selected: _bodySite == site,
                  onSelected: (sel) =>
                      setState(() => _bodySite = sel ? site : ''),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            context.appLanguage == AppLanguage.spanish
                ? 'Sensación (opcional)'
                : 'Sensation (optional)',
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final sensation in kSensationKeys)
                ChoiceChip(
                  label: Text(sensationLabel(sensation, context.appLanguage)),
                  selected: _sensation == sensation,
                  onSelected: (sel) =>
                      setState(() => _sensation = sel ? sensation : ''),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${context.appLanguage == AppLanguage.spanish ? 'Duración aprox. (horas)' : 'Approx. duration (hours)'}: '
            '${_durationHours.toStringAsFixed(1)}',
          ),
          Slider(
            value: _durationHours,
            min: 0,
            max: 72,
            divisions: 72,
            onChanged: (v) => setState(() => _durationHours = v),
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
            onPressed: _pendingSymptoms.isEmpty ? null : _saveSymptom,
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
