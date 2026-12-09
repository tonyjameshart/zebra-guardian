import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/allergy_profile.dart';
import '../../core/models/log_entries.dart';
import '../../core/models/product.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../scan/verdict_engine.dart';
import '../voice/voice_text_field.dart';
import 'log_flow.dart';
import 'log_shared.dart';
import 'photo_attach_field.dart';

/// Log a meal: type, foods, two toggles, optional favorite. One of
/// the four per-type log pages that replaced the single all-in-one
/// LogPage (Tony, 2026-11-07: a page per log type). Writes to the
/// encrypted local store through the repository, exactly as the old
/// page did.
///
/// Favorite meals re-log in one tap and recent meals refill the form
/// from a chip; both live at the top of this page (in the old guided
/// mode they rode along on the meal step). The foods field gives a
/// heads-up when a typed food matches the user's allergy profile
/// (label information only; the package is the source of truth).
///
/// Bilingual rule (Tony, 2026-11-04): meal types DISPLAY localized
/// but the value saved stays the canonical English name, like the
/// symptom chips. The patient's own words (foods, notes) are always
/// saved exactly as entered.
class MealLogPage extends StatefulWidget {
  const MealLogPage({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<MealLogPage> createState() => _MealLogPageState();
}

class _MealLogPageState extends State<MealLogPage> {
  String _mealType = mealTypeForTime(DateTime.now());
  final TextEditingController _foodsController = TextEditingController();
  final TextEditingController _mealNotesController = TextEditingController();
  // Never default ON (scenario test, 2026-12-06): an untouched
  // toggle must not print a gluten-free claim nobody made.
  bool _glutenFree = false;
  bool _ateOut = false;
  bool _saveAsFavorite = false;

  /// Attached photo (v17 change set 2), held as bytes until the
  /// entry is saved: a photo is only stored when its entry is.
  Uint8List? _mealPhotoBytes;

  /// Derived keystroke state (v17 change set 3): the foods text
  /// feeds the allergen heads-up label set; the page rebuilds only
  /// when that set actually changes, not on every keystroke.
  List<String> _headsUpLabels = const [];

  AllergyProfile _profile = AllergyProfile.defaults();
  List<MealEntry> _recentMeals = const [];
  List<FavoriteItem> _mealFavorites = const [];

  StreamSubscription<AllergyProfile>? _profileSub;
  StreamSubscription<List<MealEntry>>? _mealsSub;
  StreamSubscription<List<FavoriteItem>>? _favoritesSub;

  bool _guided = false;

  static const List<String> _mealTypes = [
    'Breakfast',
    'Lunch',
    'Dinner',
    'Snack',
  ];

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
    loadGuidedMode(widget.repository).then((guided) {
      if (mounted && guided) setState(() => _guided = true);
    });
    // Keystroke-rebuild fix (v17 change set 3): this listener used
    // to setState on EVERY keystroke. The foods text feeds exactly
    // one derived thing (the allergen heads-up), so the page
    // rebuilds only when that derived value actually changes.
    _foodsController.addListener(_foodsChanged);
  }

  void _foodsChanged() {
    final labels = const VerdictEngine()
        .profileLabelsIn(_foodsController.text, _profile);
    if (listEquals(labels, _headsUpLabels)) return;
    _headsUpLabels = labels;
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _profileSub?.cancel();
    _mealsSub?.cancel();
    _favoritesSub?.cancel();
    _foodsController.dispose();
    _mealNotesController.dispose();
    super.dispose();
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
      photoId: await storePendingLogPhoto(widget.repository, _mealPhotoBytes),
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
    showLogSnack(context, context.strings.mealLogged(_mealTypeDisplay(_mealType)));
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
    showLogSnack(context, context.strings.loggedAgain(favorite.label));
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

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.logAMeal)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(24, 24, 24, pageBottomInset(context, 24)),
        children: [
          if (_guided) ...[
            const GuidedStepHeader(step: mealLogStep),
            const SizedBox(height: 16),
          ],
          ..._favoritesAndRecents(context),
          Text(s.logAMeal, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          DropdownButton<String>(
            value: _mealType,
            // Expanded (accessibility pass 2026-11-09): the
            // button otherwise sizes to its widest item, and at
            // 200 percent text that intrinsic row overflows the
            // page width. Expanded bounds the value inside the
            // full-width button instead.
            isExpanded: true,
            items: [
              for (final type in _mealTypes)
                DropdownMenuItem(
                  value: type,
                  child: Text(_mealTypeDisplay(type)),
                ),
            ],
            onChanged: (value) =>
                setState(() => _mealType = value ?? _mealType),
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
          if (_guided) ...[
            const SizedBox(height: 24),
            GuidedNavRow(step: mealLogStep, repository: widget.repository),
          ],
        ],
      ),
    );
  }
}
