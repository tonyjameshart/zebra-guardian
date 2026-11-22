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
  final TextEditingController _customFactorController =
      TextEditingController();
  final TextEditingController _symptomNotesController =
      TextEditingController();
  List<SymptomEntry> _symptomHistory = const [];
  StreamSubscription<List<SymptomEntry>>? _symptomsSub;

  List<WatchedTrigger> _watchedTriggers = const [];
  StreamSubscription<List<WatchedTrigger>>? _watchedSub;

  AllergyProfile _profile = AllergyProfile.defaults();
  StreamSubscription<AllergyProfile>? _profileSub;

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
      if (mounted) setState(() => _profile = p);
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

  /// Symptoms the user has logged before that are not in the active
  /// pack's list, most recent first. These are the custom symptoms:
  /// they come back as chips so typing one is a one-time cost.
  List<String> get _previousCustomSymptoms {
    final listed = packById(
      _profile.packId,
    ).symptomOptions.map((s) => s.toLowerCase()).toSet();
    final seen = <String>{};
    final result = <String>[];
    for (final entry in _symptomHistory) {
      if (listed.contains(entry.symptom.toLowerCase())) continue;
      if (seen.add(entry.symptom.toLowerCase())) result.add(entry.symptom);
      if (result.length >= 12) break;
    }
    return result;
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
    await repo.logSymptom(
      symptom: symptom,
      severity: _severity,
      notes: notes,
      photoId: await storePendingLogPhoto(repo, _symptomPhotoBytes),
    );
    if (!mounted) return;
    final message = context.strings.symptomLogged(symptom, _severity);
    // showLogSnack announces as well as showing (2026-11-09).
    showLogSnack(context, message);
    setState(() {
      _restAfterSave = savedSeverity >= 3;
      _symptom = null;
      _factors.clear();
      _customSymptomController.clear();
      _symptomNotesController.clear();
      _symptomPhotoBytes = null;
    });
  }

  /// Factor chips for the symptom log: the active pack's factors plus
  /// any watched triggers from the MCAS watchlist, so a watched trigger
  /// is one tap to log. Deduplicated, pack order first. The values
  /// here stay canonical English (they are what gets saved); the chip
  /// labels go through [_factorDisplay], which swaps in the pack's
  /// Spanish labels in Spanish mode (v16 pack-content pass).
  List<String> _factorOptions() {
    final seen = <String>{};
    final options = <String>[];
    for (final factor in packById(_profile.packId).factorOptions) {
      if (seen.add(factor.toLowerCase())) options.add(factor);
    }
    for (final trigger in _watchedTriggers) {
      if (seen.add(trigger.name.toLowerCase())) options.add(trigger.name);
    }
    return options;
  }

  /// Display label for a canonical factor or watched-trigger name:
  /// the pack's Spanish label in Spanish mode, the canonical name
  /// otherwise (and for anything the pack does not translate, such
  /// as the user's own custom factors, which are not in this list).
  String _factorDisplay(String canonical) {
    if (context.appLanguage != AppLanguage.spanish) return canonical;
    return packById(_profile.packId).labelEsFor(canonical);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    final spanish = context.appLanguage == AppLanguage.spanish;
    final pack = packById(_profile.packId);
    return Scaffold(
      appBar: AppBar(title: Text(s.logASymptom)),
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
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < pack.symptomOptions.length; i++)
                ChoiceChip(
                  label: Text(
                    spanish ? pack.symptomLabelEs(i) : pack.symptomOptions[i],
                  ),
                  selected: _symptom == pack.symptomOptions[i] &&
                      _customSymptomController.text.trim().isEmpty,
                  onSelected: (_) => setState(() {
                    _restAfterSave = false;
                    _symptom = pack.symptomOptions[i];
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
                    selected: _symptom == symptom &&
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
