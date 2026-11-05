import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/a11y.dart';
import '../../core/database/log_repository.dart';
import '../../core/models/allergy_profile.dart';
import '../../core/models/log_entries.dart';
import '../../core/models/product.dart';
import '../../core/photos/photo_store.dart';
import '../../l10n/app_language.dart';
import '../import/dose_by_bottle_page.dart';
import '../import/photo_capture.dart';
import '../import/photo_text.dart';
import '../medications/medication_schedules_section.dart';
import '../packs/condition_pack.dart';
import '../scan/verdict_engine.dart';
import '../voice/voice_text_field.dart';
import 'photo_attach_field.dart';
import 'vitals_photo.dart';

/// Log: the 10-second logging surface. Symptom (pick, rate, save), meal
/// (type, foods, two toggles), and medication (name, dose). Everything
/// writes to the encrypted local store through the repository.
///
/// Custom text rule (Tony, 2026-11-04): no log is a closed list. A
/// symptom that is not in the pack's chips can be typed (or dictated)
/// in the custom symptom field, factors can be added in your own
/// words, and every section carries an optional free-text notes
/// field. Symptoms typed once come back as chips ("logged before"),
/// read from the symptom history, so custom text is a one-time cost.
///
/// Bilingual rule (Tony, 2026-11-04): the page renders in the app
/// language (English / Spanish). Pack symptom chips DISPLAY in
/// Spanish when Spanish is active (the pack carries Spanish labels),
/// but the value saved stays the canonical English name, so pattern
/// detection and reports read one vocabulary. Meal types and vitals
/// positions follow the same rule: localized display, canonical
/// storage. The patient's own words (custom symptoms, factors,
/// foods, notes) are always saved exactly as entered.
///
/// Guided mode (low-effort plan, 2026-11-04): when the `guided_mode`
/// setting is on, the page asks one thing at a time: a step header,
/// four big step buttons, and only the active section on screen,
/// with Back / Next. Made for brain fog, fatigue, and bad days.
///
/// Effortless touches: favorite meals re-log in one tap, recent meals
/// refill the form from a chip, and the foods field gives a heads-up
/// when a typed food matches the user's allergy profile (label
/// information only; the package is the source of truth).
class LogPage extends StatefulWidget {
  const LogPage({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<LogPage> createState() => _LogPageState();
}

class _LogPageState extends State<LogPage> {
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

  String _vitalsPosition = 'Sitting';
  final TextEditingController _heartRateController = TextEditingController();
  final TextEditingController _systolicController = TextEditingController();
  final TextEditingController _diastolicController = TextEditingController();

  List<WatchedTrigger> _watchedTriggers = const [];
  StreamSubscription<List<WatchedTrigger>>? _watchedSub;

  String _mealType = 'Lunch';
  final TextEditingController _foodsController = TextEditingController();
  final TextEditingController _mealNotesController = TextEditingController();
  bool _glutenFree = true;
  bool _ateOut = false;
  bool _saveAsFavorite = false;

  final TextEditingController _medNameController = TextEditingController();
  final TextEditingController _medDoseController = TextEditingController();
  final TextEditingController _medNotesController = TextEditingController();
  String _medStatus = 'taken';

  final TextEditingController _vitalsNotesController =
      TextEditingController();

  /// Attached photos (v17 change set 2), held as bytes until the
  /// entry is saved: a photo is only stored when its entry is.
  Uint8List? _symptomPhotoBytes;
  Uint8List? _mealPhotoBytes;
  Uint8List? _vitalsPhotoBytes;

  /// Derived keystroke state (v17 change set 3): what the two text
  /// listeners actually feed. The page rebuilds only when one of
  /// these changes, not on every keystroke.
  List<String> _headsUpLabels = const [];
  bool _customSymptomEmpty = true;

  AllergyProfile _profile = AllergyProfile.defaults();
  List<MealEntry> _recentMeals = const [];
  List<FavoriteItem> _mealFavorites = const [];

  StreamSubscription<AllergyProfile>? _profileSub;
  StreamSubscription<List<MealEntry>>? _mealsSub;
  StreamSubscription<List<FavoriteItem>>? _favoritesSub;

  /// Guided mode (one section at a time) and the active step:
  /// 0 symptom, 1 meal, 2 medication, 3 vitals.
  bool _guided = false;
  int _guidedStep = 0;

  static const List<String> _mealTypes = [
    'Breakfast',
    'Lunch',
    'Dinner',
    'Snack',
  ];

  static const List<String> _positions = ['Lying', 'Sitting', 'Standing'];

  @override
  void initState() {
    super.initState();
    _profileSub = widget.repository.watchProfile().listen((p) {
      if (mounted) {
        setState(() => _profile = p);
        _foodsChanged();
      }
    });
    _mealsSub = widget.repository.watchMeals().listen((m) {
      if (mounted) setState(() => _recentMeals = m.take(6).toList());
    });
    _favoritesSub = widget.repository.watchFavorites().listen((f) {
      if (mounted) {
        setState(
          () =>
              _mealFavorites = f.where((item) => item.kind == 'meal').toList(),
        );
      }
    });
    _watchedSub = widget.repository.watchWatchedTriggers().listen((w) {
      if (mounted) setState(() => _watchedTriggers = w);
    });
    _symptomsSub = widget.repository.watchSymptoms().listen((s) {
      if (mounted) setState(() => _symptomHistory = s);
    });
    widget.repository.getSetting('guided_mode').then((value) {
      if (mounted && value == 'true') setState(() => _guided = true);
    });
    // Keystroke-rebuild fix (v17 change set 3): these listeners used
    // to setState on EVERY keystroke, rebuilding the whole form per
    // character. Each field's text feeds exactly one derived thing
    // (the foods text feeds the allergen heads-up; the custom
    // symptom text feeds chip selection states and the save
    // button's enabled state through its emptiness), so the page
    // rebuilds only when that derived value actually changes.
    _foodsController.addListener(_foodsChanged);
    _customSymptomController.addListener(_customSymptomChanged);
  }

  void _foodsChanged() {
    final labels = const VerdictEngine()
        .profileLabelsIn(_foodsController.text, _profile);
    if (listEquals(labels, _headsUpLabels)) return;
    _headsUpLabels = labels;
    if (mounted) setState(() {});
  }

  void _customSymptomChanged() {
    final empty = _customSymptomController.text.trim().isEmpty;
    if (empty == _customSymptomEmpty) return;
    _customSymptomEmpty = empty;
    if (mounted) setState(() {});
  }

  /// Stores pending photo bytes through the photo store and returns
  /// the new photo id, or null when there is no photo or the store
  /// is unavailable. Called only from save handlers: attaching is
  /// staging, saving is the commit.
  Future<String?> _storePendingPhoto(Uint8List? bytes) async {
    if (bytes == null) return null;
    final stored = await PhotoStore(widget.repository).savePhoto(bytes);
    return stored?.id;
  }

  @override
  void dispose() {
    _profileSub?.cancel();
    _mealsSub?.cancel();
    _favoritesSub?.cancel();
    _watchedSub?.cancel();
    _symptomsSub?.cancel();
    _foodsController.dispose();
    _mealNotesController.dispose();
    _medNameController.dispose();
    _medDoseController.dispose();
    _medNotesController.dispose();
    _vitalsNotesController.dispose();
    _customSymptomController.dispose();
    _customFactorController.dispose();
    _symptomNotesController.dispose();
    _heartRateController.dispose();
    _systolicController.dispose();
    _diastolicController.dispose();
    super.dispose();
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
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
    final factors = _factors.toList()..sort();
    final extra = _symptomNotesController.text.trim();
    final notes = [
      if (factors.isNotEmpty) 'Factors: ${factors.join(', ')}',
      if (extra.isNotEmpty) extra,
    ].join('; ');
    await widget.repository.logSymptom(
      symptom: symptom,
      severity: _severity,
      notes: notes,
      photoId: await _storePendingPhoto(_symptomPhotoBytes),
    );
    if (!mounted) return;
    final message = context.strings.symptomLogged(symptom, _severity);
    _snack(message);
    announceForScreenReader(context, message);
    setState(() {
      _symptom = null;
      _factors.clear();
      _customSymptomController.clear();
      _symptomNotesController.clear();
      _symptomPhotoBytes = null;
    });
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
      _snack(context.strings.enterVitalFirst);
      return;
    }
    await widget.repository.logVitals(
      position: _vitalsPosition,
      heartRate: heartRate,
      systolic: systolic,
      diastolic: diastolic,
      notes: _vitalsNotesController.text.trim(),
      photoId: await _storePendingPhoto(_vitalsPhotoBytes),
    );
    if (!mounted) return;
    _snack(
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
        _snack(s.photoReadFailed);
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
      _snack(s.cuffPrefillNote);
    } catch (_) {
      if (!mounted) return;
      _snack(s.photoReadFailed);
    }
  }

  List<String> get _typedFoods => _foodsController.text
      .split(',')
      .map((f) => f.trim())
      .where((f) => f.isNotEmpty)
      .toList();

  String _mealTypeDisplay(String canonical) {
    final index = _mealTypes.indexOf(canonical);
    return index < 0 ? canonical : context.strings.mealTypes[index];
  }

  Future<void> _saveMeal() async {
    final foods = _typedFoods;
    final notes = _mealNotesController.text.trim();
    await widget.repository.logMeal(
      mealType: _mealType,
      foods: foods,
      glutenFree: _glutenFree,
      ateOut: _ateOut,
      notes: notes,
      photoId: await _storePendingPhoto(_mealPhotoBytes),
    );
    if (_saveAsFavorite) {
      await widget.repository.addFavorite(
        kind: 'meal',
        label: foods.isEmpty ? _mealType : '$_mealType: ${foods.first}',
        payload: {
          'mealType': _mealType,
          'foods': foods,
          'glutenFree': _glutenFree,
          'ateOut': _ateOut,
          'notes': notes,
        },
      );
    }
    if (!mounted) return;
    _snack(context.strings.mealLogged(_mealTypeDisplay(_mealType)));
    _foodsController.clear();
    _mealNotesController.clear();
    setState(() {
      _saveAsFavorite = false;
      _mealPhotoBytes = null;
    });
  }

  Future<void> _relogFavorite(FavoriteItem favorite) async {
    final payload = favorite.payload;
    await widget.repository.logMeal(
      mealType: (payload['mealType'] as String?) ?? 'Meal',
      foods: ((payload['foods'] as List?) ?? const []).cast<String>(),
      glutenFree: (payload['glutenFree'] as bool?) ?? true,
      ateOut: (payload['ateOut'] as bool?) ?? false,
      notes: (payload['notes'] as String?) ?? '',
    );
    if (!mounted) return;
    _snack(context.strings.loggedAgain(favorite.label));
  }

  void _fillFromRecent(MealEntry meal) {
    setState(() {
      _mealType = meal.mealType;
      _foodsController.text = meal.foods.join(', ');
      _glutenFree = meal.glutenFree;
      _ateOut = meal.ateOut;
      _mealNotesController.text = meal.notes;
    });
  }

  Future<void> _saveMedication() async {
    final name = _medNameController.text.trim();
    if (name.isEmpty) return;
    await widget.repository.logMedication(
      name: name,
      dose: _medDoseController.text.trim(),
      status: _medStatus,
      notes: _medNotesController.text.trim(),
    );
    if (!mounted) return;
    _snack(
      context.strings.medicationLogged(name, _medStatus == 'taken'),
    );
    _medNameController.clear();
    _medDoseController.clear();
    _medNotesController.clear();
  }

  /// A heads-up when a typed food matches the allergy profile. Label
  /// information only: it never blocks the log, and it says the package
  /// is the source of truth.
  List<Widget> _allergenHeadsUp(BuildContext context) {
    // Reads the derived label set the foods listener maintains, so
    // this costs nothing per build and rebuilds happen only when
    // the set changes (see _foodsChanged).
    final labels = _headsUpLabels;
    if (labels.isEmpty) return const [];
    final theme = Theme.of(context);
    return [
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.warning_amber,
              color: theme.colorScheme.onErrorContainer,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                context.strings.headsUp(labels.join(', ')),
                style: TextStyle(color: theme.colorScheme.onErrorContainer),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (_guided) return _guidedBuild(context);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        ..._favoritesAndRecents(context),
        ..._symptomSection(context),
        const Divider(height: 48),
        ..._mealSection(context),
        const Divider(height: 48),
        ..._medicationSection(context),
        const Divider(height: 48),
        MedicationSchedulesSection(repository: widget.repository),
        const Divider(height: 48),
        ..._vitalsSection(context),
      ],
    );
  }

  /// Guided mode: a step header, the four steps as big numbered
  /// buttons, only the active section, and Back / Next at 48dp.
  /// Favorites and recents ride along on the meal step, where their
  /// one-tap re-logs belong.
  Widget _guidedBuild(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    final stepTitles = [
      s.logASymptom,
      s.logAMeal,
      s.logAMedication,
      s.logVitals,
    ];
    final sections = [
      _symptomSection(context),
      _mealSection(context),
      _medicationSection(context),
      _vitalsSection(context),
    ];
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          s.guidedStep(_guidedStep + 1, 4),
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < 4; i++)
              ChoiceChip(
                label: Text('${i + 1}. ${stepTitles[i]}'),
                selected: _guidedStep == i,
                onSelected: (_) => setState(() => _guidedStep = i),
              ),
          ],
        ),
        const Divider(height: 40),
        if (_guidedStep == 1) ..._favoritesAndRecents(context),
        ...sections[_guidedStep],
        if (_guidedStep == 2) ...[
          const Divider(height: 48),
          MedicationSchedulesSection(repository: widget.repository),
        ],
        const SizedBox(height: 24),
        Row(
          children: [
            if (_guidedStep > 0)
              OutlinedButton(
                onPressed: () => setState(() => _guidedStep--),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                ),
                child: Text(s.guidedBack),
              ),
            const Spacer(),
            if (_guidedStep < 3)
              FilledButton(
                onPressed: () => setState(() => _guidedStep++),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 48),
                ),
                child: Text(s.guidedNext),
              ),
          ],
        ),
      ],
    );
  }

  List<Widget> _favoritesAndRecents(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    return [
      if (_mealFavorites.isNotEmpty) ...[
        Text(s.favoriteMeals, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final favorite in _mealFavorites)
              ActionChip(
                avatar: const Icon(Icons.star, size: 18),
                label: Text(favorite.label),
                onPressed: () => _relogFavorite(favorite),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(s.oneTapLogsAgain),
        const Divider(height: 40),
      ],
      if (_recentMeals.isNotEmpty) ...[
        Text(s.recentMeals, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final meal in _recentMeals)
              ActionChip(
                avatar: const Icon(Icons.history, size: 18),
                label: Text(
                  meal.foods.isEmpty
                      ? _mealTypeDisplay(meal.mealType)
                      : '${_mealTypeDisplay(meal.mealType)}: ${meal.foods.first}',
                ),
                onPressed: () => _fillFromRecent(meal),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(s.tapToRefill),
        const Divider(height: 40),
      ],
    ];
  }

  List<Widget> _symptomSection(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    final spanish = context.appLanguage == AppLanguage.spanish;
    final pack = packById(_profile.packId);
    return [
      Text(s.logASymptom, style: theme.textTheme.headlineSmall),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var i = 0; i < pack.symptomOptions.length; i++)
            ChoiceChip(
              label: Text(
                spanish
                    ? pack.symptomLabelEs(i)
                    : pack.symptomOptions[i],
              ),
              selected: _symptom == pack.symptomOptions[i] &&
                  _customSymptomController.text.trim().isEmpty,
              onSelected: (_) => setState(() {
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
    ];
  }

  List<Widget> _mealSection(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    return [
      Text(s.logAMeal, style: theme.textTheme.headlineSmall),
      const SizedBox(height: 8),
      DropdownButton<String>(
        value: _mealType,
        items: [
          for (final type in _mealTypes)
            DropdownMenuItem(
              value: type,
              child: Text(_mealTypeDisplay(type)),
            ),
        ],
        onChanged: (value) => setState(() => _mealType = value ?? _mealType),
      ),
      VoiceTextField(
        controller: _foodsController,
        labelText: s.foodsLabel,
        hintText: s.foodsHint,
      ),
      VoiceTextField(
        controller: _mealNotesController,
        labelText: s.notesOptional,
        hintText: s.mealNotesHint,
      ),
      ..._allergenHeadsUp(context),
      SwitchListTile(
        title: Text(s.glutenFree),
        value: _glutenFree,
        onChanged: (value) => setState(() => _glutenFree = value),
      ),
      SwitchListTile(
        title: Text(s.ateOut),
        value: _ateOut,
        onChanged: (value) => setState(() => _ateOut = value),
      ),
      CheckboxListTile(
        title: Text(s.saveAsFavorite),
        value: _saveAsFavorite,
        onChanged: (value) =>
            setState(() => _saveAsFavorite = value ?? false),
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: EdgeInsets.zero,
      ),
      PhotoAttachField(
        hasPhoto: _mealPhotoBytes != null,
        onPicked: (bytes) => setState(() => _mealPhotoBytes = bytes),
        onRemoved: () => setState(() => _mealPhotoBytes = null),
      ),
      const SizedBox(height: 12),
      FilledButton(
        onPressed: _saveMeal,
        style: FilledButton.styleFrom(minimumSize: const Size(0, 56)),
        child: Text(s.logMealAction),
      ),
    ];
  }

  List<Widget> _medicationSection(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    return [
      Text(s.logAMedication, style: theme.textTheme.headlineSmall),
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
        onPressed: _saveMedication,
        style: FilledButton.styleFrom(minimumSize: const Size(0, 56)),
        child: Text(s.logMedicationAction),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => DoseByBottlePage(repository: widget.repository),
          ),
        ),
        icon: const Icon(Icons.medication_outlined),
        label: Text(s.photoOfBottleAction),
        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
      ),
    ];
  }

  List<Widget> _vitalsSection(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    return [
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
    ];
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
}
