import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/log_entries.dart';

/// Today: one calm view of what has been logged today, with the option
/// to remove an entry logged by mistake.
class TodayPage extends StatefulWidget {
  const TodayPage({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> {
  late Future<_TodayData> _data;

  @override
  void initState() {
    super.initState();
    _data = _load();
  }

  Future<_TodayData> _load() async {
    final symptoms = await widget.repository.symptoms();
    final meals = await widget.repository.meals();
    final medications = await widget.repository.medications();
    final now = DateTime.now();
    bool isToday(DateTime t) =>
        t.year == now.year && t.month == now.month && t.day == now.day;
    return _TodayData(
      symptoms: symptoms.where((e) => isToday(e.timestamp)).toList(),
      meals: meals.where((e) => isToday(e.timestamp)).toList(),
      medications: medications.where((e) => isToday(e.timestamp)).toList(),
    );
  }

  void _reload() => setState(() => _data = _load());

  String _time(DateTime t) {
    final hour12 = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final minute = t.minute.toString().padLeft(2, '0');
    final suffix = t.hour < 12 ? 'AM' : 'PM';
    return '$hour12:$minute $suffix';
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_TodayData>(
      future: _data,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
              child: Text('Could not load today: ${snapshot.error}'));
        }
        final data = snapshot.data!;
        final total =
            data.symptoms.length + data.meals.length + data.medications.length;
        if (total == 0) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Today\n\nNothing logged yet today. The Log tab is the '
                'fast way in: pick a symptom, rate it, done.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Today: ${data.symptoms.length} symptoms, '
              '${data.meals.length} meals, '
              '${data.medications.length} medications',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            for (final e in data.symptoms)
              ListTile(
                leading: const Icon(Icons.healing),
                title: Text('${e.symptom} (severity ${e.severity} of 5)'),
                subtitle: Text(_time(e.timestamp)),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    await widget.repository.deleteSymptom(e.id);
                    _reload();
                  },
                ),
              ),
            for (final e in data.meals)
              ListTile(
                leading: const Icon(Icons.restaurant),
                title: Text(
                  '${e.mealType}: '
                  '${e.foods.isEmpty ? '(no foods listed)' : e.foods.join(', ')}',
                ),
                subtitle: Text(
                  '${_time(e.timestamp)}'
                  '${e.glutenFree ? ' · gluten-free' : ' · not gluten-free'}'
                  '${e.ateOut ? ' · ate out' : ''}',
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    await widget.repository.deleteMeal(e.id);
                    _reload();
                  },
                ),
              ),
            for (final e in data.medications)
              ListTile(
                leading: const Icon(Icons.medication),
                title: Text(e.dose.isEmpty ? e.name : '${e.name} ${e.dose}'),
                subtitle: Text(_time(e.timestamp)),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    await widget.repository.deleteMedication(e.id);
                    _reload();
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

class _TodayData {
  const _TodayData({
    required this.symptoms,
    required this.meals,
    required this.medications,
  });

  final List<SymptomEntry> symptoms;
  final List<MealEntry> meals;
  final List<MedicationEntry> medications;
}
