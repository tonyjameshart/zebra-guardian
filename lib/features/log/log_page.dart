import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../packs/condition_pack.dart';

/// Log: the 10-second logging surface. Symptom (pick, rate, save), meal
/// (type, foods, two toggles), and medication (name, dose). Everything
/// writes to the encrypted local store through the repository.
class LogPage extends StatefulWidget {
  const LogPage({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<LogPage> createState() => _LogPageState();
}

class _LogPageState extends State<LogPage> {
  String? _symptom;
  int _severity = 3;

  String _mealType = 'Lunch';
  final TextEditingController _foodsController = TextEditingController();
  bool _glutenFree = true;
  bool _ateOut = false;

  final TextEditingController _medNameController = TextEditingController();
  final TextEditingController _medDoseController = TextEditingController();

  static const List<String> _mealTypes = [
    'Breakfast',
    'Lunch',
    'Dinner',
    'Snack',
  ];

  @override
  void dispose() {
    _foodsController.dispose();
    _medNameController.dispose();
    _medDoseController.dispose();
    super.dispose();
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _saveSymptom() async {
    final symptom = _symptom;
    if (symptom == null) return;
    await widget.repository.logSymptom(
      symptom: symptom,
      severity: _severity,
    );
    _snack('Logged: $symptom, severity $_severity of 5');
    setState(() => _symptom = null);
  }

  Future<void> _saveMeal() async {
    final foods = _foodsController.text
        .split(',')
        .map((f) => f.trim())
        .where((f) => f.isNotEmpty)
        .toList();
    await widget.repository.logMeal(
      mealType: _mealType,
      foods: foods,
      glutenFree: _glutenFree,
      ateOut: _ateOut,
    );
    _snack('Logged: $_mealType');
    _foodsController.clear();
  }

  Future<void> _saveMedication() async {
    final name = _medNameController.text.trim();
    if (name.isEmpty) return;
    await widget.repository.logMedication(
      name: name,
      dose: _medDoseController.text.trim(),
    );
    _snack('Logged: $name');
    _medNameController.clear();
    _medDoseController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('Log a symptom', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final symptom in celiacPack.symptomOptions)
              ChoiceChip(
                label: Text(symptom),
                selected: _symptom == symptom,
                onSelected: (_) => setState(() => _symptom = symptom),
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
          onChanged: (value) =>
              setState(() => _mealType = value ?? _mealType),
        ),
        TextField(
          controller: _foodsController,
          decoration: const InputDecoration(
            labelText: 'Foods (comma separated)',
            hintText: 'rice bowl, grilled chicken, salad',
          ),
        ),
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
        FilledButton(
          onPressed: _saveMeal,
          child: const Text('Log meal'),
        ),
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
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _saveMedication,
          child: const Text('Log medication'),
        ),
      ],
    );
  }
}
