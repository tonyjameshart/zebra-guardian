/// The flare check-in: the lowest-effort symptom log in the app,
/// built for the worst moment, not the best one (low-effort plan,
/// 2026-11-04).
///
/// One screen, big targets, no required typing:
/// 1. How do you feel? Three 64dp buttons with faces and words.
/// 2. What symptom? The pack's chips (optional), shown in the app
///    language, saved under their canonical English names.
/// 3. How strong? Five faces-and-words severity options, never a
///    bare number.
/// 4. Tell me what happened: a voice field (typing equally welcome).
/// 5. When: Now, or Earlier today. Then one 56dp Save.
///
/// Symptoms are multi-select (2026-11-07): a flare rarely travels
/// alone. Saving logs ONE entry per picked symptom — same moment,
/// severity, notes and photo — so storage, patterns, digests and
/// reports keep their one-symptom-per-entry shape and simply see
/// each symptom. Saving with no symptom picked logs the feeling
/// itself as the symptom (canonical values 'Feeling okay' /
/// 'Feeling not great' / 'Feeling bad'), so a check-in is never
/// blocked by vocabulary. One exception (2026-12-04): a "Feeling
/// okay" check-in with no symptom picked logs the canonical
/// 'Feeling well' entry at severity 0 — no pain and no ailments
/// is a good day to record, not a mild symptom.
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/allergy_profile.dart';
import '../../core/models/log_entries.dart';
import '../../core/photos/photo_store.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../../theme/zara_alive.dart';
import '../packs/condition_pack.dart';
import '../voice/voice_text_field.dart';
import 'log_shared.dart';
import 'photo_attach_field.dart';
import 'symptom_log_report_page.dart';

class FlareLogPage extends StatefulWidget {
  const FlareLogPage({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<FlareLogPage> createState() => _FlareLogPageState();
}

class _FlareLogPageState extends State<FlareLogPage> {
  /// 0 = okay, 1 = not great, 2 = bad. Defaults to not great: people
  /// open this page because something is wrong.
  int _feeling = 1;
  int _severity = 3;

  /// Picked symptoms, canonical English as stored. A set, not a
  /// single value: the user can pick every symptom that applies.
  final Set<String> _symptoms = {};
  bool _earlierToday = false;

  /// An optional photo for the check-in (v17 change set 2): attach
  /// only. The check-in stays taps-first; the camera is never the
  /// way this form is filled in, it just lets a visible symptom
  /// ride along as evidence.
  Uint8List? _photoBytes;
  final TextEditingController _notesController = TextEditingController();

  AllergyProfile _profile = AllergyProfile.defaults();
  StreamSubscription<AllergyProfile>? _profileSub;

  /// The packs toggled on in the real app (T1 active set). Loaded
  /// from settings whenever the profile changes; defaults to the
  /// profile's primary pack until the load lands, so the page never
  /// shows an empty chip row while waiting.
  Set<String> _activePackIds = {'celiac'};

  static const List<String> _feelingSymptoms = [
    'Feeling okay',
    'Feeling not great',
    'Feeling bad',
  ];

  static const List<IconData> _feelingIcons = [
    Icons.sentiment_satisfied_alt,
    Icons.sentiment_neutral,
    Icons.sentiment_very_dissatisfied,
  ];

  static const List<IconData> _severityIcons = [
    Icons.sentiment_very_satisfied,
    Icons.sentiment_satisfied,
    Icons.sentiment_neutral,
    Icons.sentiment_dissatisfied,
    Icons.sentiment_very_dissatisfied,
  ];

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
    _refreshActivePacks(_profile.packId);
  }

  @override
  void dispose() {
    _profileSub?.cancel();
    _notesController.dispose();
    super.dispose();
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

  List<String> _feelingLabels(AppStrings s) => [
    s.feelingOkay,
    s.feelingNotGreat,
    s.feelingBad,
  ];

  Future<void> _save(AppStrings s) async {
    // One entry per picked symptom, in the merged packs' display
    // order so simultaneous entries read consistently everywhere
    // they list.
    final picked = [
      for (final option in _mergedSymptoms)
        if (_symptoms.contains(option)) option,
    ];
    // A good check-in with nothing picked is the feeling-well log
    // (2026-12-04): the canonical no-ailments entry at severity 0.
    // Any other no-symptom save keeps the feeling-as-symptom
    // fallback below.
    final wellCheckIn = picked.isEmpty && _feeling == 0;
    final symptomsToLog = wellCheckIn
        ? const [kFeelingWellSymptom]
        : picked.isEmpty
        ? [_feelingSymptoms[_feeling]]
        : picked;
    final extra = _notesController.text.trim();
    final notes = [
      // Canonical English in the stored note, whichever language
      // the check-in was made in; the patient's own words follow.
      'Check-in: ${_feelingSymptoms[_feeling]}',
      if (extra.isNotEmpty) extra,
    ].join('; ');
    final now = DateTime.now();
    final at = _earlierToday ? DateTime(now.year, now.month, now.day, 9) : now;
    // The save confirms with the recorded-entry dialog and a
    // failure shows its reason (2026-12-04 fix). Before this, the
    // only feedback was a snackbar, and any throw in the save —
    // photo store or insert — left the page sitting there with
    // nothing recorded and no message at all.
    try {
      String? photoId;
      final bytes = _photoBytes;
      if (bytes != null) {
        final stored = await PhotoStore(widget.repository).savePhoto(bytes);
        photoId = stored?.id;
      }
      final saved = <SymptomEntry>[];
      for (final symptom in symptomsToLog) {
        saved.add(
          await widget.repository.logSymptom(
            symptom: symptom,
            severity: wellCheckIn ? 0 : _severity,
            notes: notes,
            photoId: photoId,
            at: at,
          ),
        );
      }
      if (!mounted) return;
      final viewReport = await showSymptomSavedDialog(context, entries: saved);
      if (!mounted) return;
      if (viewReport == true) {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                SymptomLogReportPage(repository: widget.repository, day: at),
          ),
        );
        if (!mounted) return;
      }
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      await showSymptomSaveErrorDialog(context, '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final spanish = context.appLanguage == AppLanguage.spanish;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.flareTitle)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          pageBottomInset(context, AppSpacing.lg),
        ),
        children: [
          Text(s.howDoYouFeel, style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              for (var i = 0; i < 3; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _bigChoice(
                    context,
                    icon: _feelingIcons[i],
                    label: _feelingLabels(s)[i],
                    selected: _feeling == i,
                    onTap: () => setState(() {
                      _feeling = i;
                      // A bad feeling starts the severity at Strong;
                      // the user can still change it below.
                      if (i == 2 && _severity < 4) _severity = 4;
                      if (i == 0) _severity = 1;
                    }),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(s.flareWhatSymptom, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final symptom in _mergedSymptoms)
                ChoiceChip(
                  label: Text(
                    spanish
                        ? mergedSymptomLabelEs(_activeIds, symptom)
                        : symptom,
                  ),
                  selected: _symptoms.contains(symptom),
                  onSelected: (selected) => setState(() {
                    if (selected) {
                      _symptoms.add(symptom);
                    } else {
                      _symptoms.remove(symptom);
                    }
                  }),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          // Zara mirrors the check-in as it is tapped together:
          // every picked symptom shows on her, at the strength
          // picked below. She feels it with you; the chips remain
          // the record.
          Center(
            child: ZaraAlive(
              size: 120,
              symptoms: _symptoms,
              symptomLabels: [
                for (final picked in _symptoms)
                  if (_mergedSymptoms.contains(picked))
                    spanish ? mergedSymptomLabelEs(_activeIds, picked) : picked,
              ],
              severity: _severity,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(s.flareSeverity, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          severityChipScope(
            context,
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (var sev = 1; sev <= 5; sev++)
                  ChoiceChip(
                    avatar: Icon(_severityIcons[sev - 1], size: 20),
                    label: Text('${s.severityWord(sev)} ($sev)'),
                    selected: _severity == sev,
                    onSelected: (_) => setState(() => _severity = sev),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          VoiceTextField(
            controller: _notesController,
            labelText: s.flareTellMe,
            hintText: s.flareTellMeHint,
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              ChoiceChip(
                label: Text(s.flareWhenNow),
                selected: !_earlierToday,
                onSelected: (_) => setState(() => _earlierToday = false),
              ),
              ChoiceChip(
                label: Text(s.flareWhenEarlier),
                selected: _earlierToday,
                onSelected: (_) => setState(() => _earlierToday = true),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          PhotoAttachField(
            hasPhoto: _photoBytes != null,
            onPicked: (bytes) => setState(() => _photoBytes = bytes),
            onRemoved: () => setState(() => _photoBytes = null),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: () => _save(s),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 56)),
            child: Text(s.flareSave),
          ),
        ],
      ),
    );
  }

  /// A feeling button: at least 64dp tall, face plus word, selected
  /// state in the theme's terracotta. Big enough for a tremor, a
  /// thumb from bed, or low vision.
  Widget _bigChoice(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.cardRadius),
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: selected ? tokens.terracotta : scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(tokens.cardRadius),
            border: Border.all(
              color: selected ? tokens.terracotta : tokens.outline,
              width: tokens.borderWidth > 0 ? tokens.borderWidth : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 32,
                color: selected ? tokens.onTerracotta : scheme.onSurface,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: selected ? tokens.onTerracotta : scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
