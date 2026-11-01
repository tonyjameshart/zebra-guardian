import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/allergy_profile.dart';
import '../../core/models/log_entries.dart';
import '../../core/models/product.dart';
import '../medications/medication_schedules_section.dart';
import '../packs/condition_pack.dart';
import '../scan/verdict_engine.dart';

/// Log: the 10-second logging surface. Symptom (pick, rate, save), meal
/// (type, foods, two toggles), and medication (name, dose). Everything
/// writes to the encrypted local store through the repository.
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

  String _vitalsPosition = 'Sitting';
  final TextEditingController _heartRateController = TextEditingController();
  final TextEditingController _systolicController = TextEditingController();
  final TextEditingController _diastolicController = TextEditingController();

  List<WatchedTrigger> _watchedTriggers = const [];
  StreamSubscription<List<WatchedTrigger>>? _watchedSub;

  String _mealType = 'Lunch';
  final TextEditingController _foodsController = TextEditingController();
  bool _glutenFree = true;
  bool _ateOut = false;
  bool _saveAsFavorite = false;

  final TextEditingController _medNameController = TextEditingController();
  final TextEditingController _medDoseController = TextEditingController();
  String _medStatus = 'taken';

  AllergyProfile _profile = AllergyProfile.defaults();
  List<MealEntry> _recentMeals = const [];
  List<FavoriteItem> _mealFavorites = const [];

  StreamSubscription<AllergyProfile>? _profileSub;
  StreamSubscription<List<MealEntry>>? _mealsSub;
  StreamSubscription<List<FavoriteItem>>? _favoritesSub;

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
      if (mounted) setState(() => _profile = p);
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
    _foodsController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _profileSub?.cancel();
    _mealsSub?.cancel();
    _favoritesSub?.cancel();
    _watchedSub?.cancel();
    _foodsController.dispose();
    _medNameController.dispose();
    _medDoseController.dispose();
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

  Future<void> _saveSymptom() async {
    final symptom = _symptom;
    if (symptom == null) return;
    final factors = _factors.toList()..sort();
    await widget.repository.logSymptom(
      symptom: symptom,
      severity: _severity,
      notes: factors.isEmpty ? '' : 'Factors: ${factors.join(', ')}',
    );
    _snack('Logged: $symptom, severity $_severity of 5');
    setState(() {
      _symptom = null;
      _factors.clear();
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
      _snack('Enter at least one value: heart rate or blood pressure.');
      return;
    }
    await widget.repository.logVitals(
      position: _vitalsPosition,
      heartRate: heartRate,
      systolic: systolic,
      diastolic: diastolic,
    );
    _snack('Logged vitals: $_vitalsPosition');
    _heartRateController.clear();
    _systolicController.clear();
    _diastolicController.clear();
    setState(() {});
  }

  List<String> get _typedFoods => _foodsController.text
      .split(',')
      .map((f) => f.trim())
      .where((f) => f.isNotEmpty)
      .toList();

  Future<void> _saveMeal() async {
    final foods = _typedFoods;
    await widget.repository.logMeal(
      mealType: _mealType,
      foods: foods,
      glutenFree: _glutenFree,
      ateOut: _ateOut,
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
        },
      );
    }
    _snack('Logged: $_mealType');
    _foodsController.clear();
    setState(() => _saveAsFavorite = false);
  }

  Future<void> _relogFavorite(FavoriteItem favorite) async {
    final payload = favorite.payload;
    await widget.repository.logMeal(
      mealType: (payload['mealType'] as String?) ?? 'Meal',
      foods: ((payload['foods'] as List?) ?? const []).cast<String>(),
      glutenFree: (payload['glutenFree'] as bool?) ?? true,
      ateOut: (payload['ateOut'] as bool?) ?? false,
    );
    _snack('Logged again: ${favorite.label}');
  }

  void _fillFromRecent(MealEntry meal) {
    setState(() {
      _mealType = meal.mealType;
      _foodsController.text = meal.foods.join(', ');
      _glutenFree = meal.glutenFree;
      _ateOut = meal.ateOut;
    });
  }

  Future<void> _saveMedication() async {
    final name = _medNameController.text.trim();
    if (name.isEmpty) return;
    await widget.repository.logMedication(
      name: name,
      dose: _medDoseController.text.trim(),
      status: _medStatus,
    );
    _snack('Logged: $name ($_medStatus)');
    _medNameController.clear();
    _medDoseController.clear();
  }

  /// A heads-up when a typed food matches the allergy profile. Label
  /// information only: it never blocks the log, and it says the package
  /// is the source of truth.
  List<Widget> _allergenHeadsUp(BuildContext context) {
    final text = _foodsController.text;
    if (text.trim().isEmpty) return const [];
    final labels = const VerdictEngine().profileLabelsIn(text, _profile);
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
                'Heads up: this matches your profile '
                '(${labels.join(', ')}). Check the label; the package '
                'is the source of truth.',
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
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        if (_mealFavorites.isNotEmpty) ...[
          Text('Favorite meals', style: theme.textTheme.titleMedium),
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
          const Text('One tap logs it again, right now.'),
          const Divider(height: 40),
        ],
        if (_recentMeals.isNotEmpty) ...[
          Text('Recent meals', style: theme.textTheme.titleMedium),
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
                        ? meal.mealType
                        : '${meal.mealType}: ${meal.foods.first}',
                  ),
                  onPressed: () => _fillFromRecent(meal),
                ),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Tap one to refill the meal form below.'),
          const Divider(height: 40),
        ],
        Text('Log a symptom', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final symptom in packById(_profile.packId).symptomOptions)
              ChoiceChip(
                label: Text(symptom),
                selected: _symptom == symptom,
                onSelected: (_) => setState(() => _symptom = symptom),
              ),
          ],
        ),
        const SizedBox(height: 12),
        const Text('What was going on? (optional factors)'),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final factor in _factorOptions())
              FilterChip(
                label: Text(factor),
                selected: _factors.contains(factor),
                onSelected: (selected) => setState(() {
                  if (selected) {
                    _factors.add(factor);
                  } else {
                    _factors.remove(factor);
                  }
                }),
              ),
          ],
        ),
        const SizedBox(height: 12),
        const Text('Severity'),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: [
            for (var i = 1; i <= 5; i++)
              ChoiceChip(
                label: Text('$i'),
                selected: _severity == i,
                onSelected: (_) => setState(() => _severity = i),
              ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _symptom == null ? null : _saveSymptom,
          child: const Text('Log symptom'),
        ),
        const Divider(height: 48),
        Text('Log a meal', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        DropdownButton<String>(
          value: _mealType,
          items: [
            for (final type in _mealTypes)
              DropdownMenuItem(value: type, child: Text(type)),
          ],
          onChanged: (value) => setState(() => _mealType = value ?? _mealType),
        ),
        TextField(
          controller: _foodsController,
          decoration: const InputDecoration(
            labelText: 'Foods (comma separated)',
            hintText: 'rice bowl, grilled chicken, salad',
          ),
        ),
        ..._allergenHeadsUp(context),
        SwitchListTile(
          title: const Text('Gluten-free'),
          value: _glutenFree,
          onChanged: (value) => setState(() => _glutenFree = value),
        ),
        SwitchListTile(
          title: const Text('Ate out'),
          value: _ateOut,
          onChanged: (value) => setState(() => _ateOut = value),
        ),
        CheckboxListTile(
          title: const Text('Save as a favorite for one-tap re-logging'),
          value: _saveAsFavorite,
          onChanged: (value) =>
              setState(() => _saveAsFavorite = value ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        FilledButton(onPressed: _saveMeal, child: const Text('Log meal')),
        const Divider(height: 48),
        Text('Log a medication', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        TextField(
          controller: _medNameController,
          decoration: const InputDecoration(labelText: 'Medication name'),
        ),
        TextField(
          controller: _medDoseController,
          decoration: const InputDecoration(labelText: 'Dose (optional)'),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Taken'),
              selected: _medStatus == 'taken',
              onSelected: (_) => setState(() => _medStatus = 'taken'),
            ),
            ChoiceChip(
              label: const Text('Skipped'),
              selected: _medStatus == 'skipped',
              onSelected: (_) => setState(() => _medStatus = 'skipped'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _saveMedication,
          child: const Text('Log medication'),
        ),
        const Divider(height: 48),
        MedicationSchedulesSection(repository: widget.repository),
        const Divider(height: 48),
        Text('Log vitals', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        const Text(
          'Heart rate and blood pressure, with your body position, so '
          'position changes can be compared later.',
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final position in const ['Lying', 'Sitting', 'Standing'])
              ChoiceChip(
                label: Text(position),
                selected: _vitalsPosition == position,
                onSelected: (_) => setState(() => _vitalsPosition = position),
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
                decoration: const InputDecoration(
                  labelText: 'Heart rate (bpm)',
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _systolicController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Systolic'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _diastolicController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Diastolic'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _saveVitals,
          child: const Text('Log vitals'),
        ),
      ],
    );
  }

  /// Factor chips for the symptom log: the active pack's factors plus
  /// any watched triggers from the MCAS watchlist, so a watched trigger
  /// is one tap to log. Deduplicated, pack order first.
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
}
