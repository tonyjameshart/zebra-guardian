import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';

void main() {
  late AppDatabase db;
  late LogRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = LogRepository(db);
  });

  tearDown(() async => db.close());

  // Second-precision timestamps: the store keeps whole seconds.
  DateTime at(int hour) =>
      DateTime(2026, 10, 27, hour).toUtc().add(Duration.zero);

  test('symptom entries round-trip and delete', () async {
    final saved = await repo.logSymptom(
      symptom: 'Bloating',
      severity: 4,
      notes: 'after lunch',
      at: at(12),
    );
    var all = await repo.symptoms();
    expect(all, hasLength(1));
    expect(all.single.id, saved.id);
    expect(all.single.symptom, 'Bloating');
    expect(all.single.severity, 4);
    expect(all.single.notes, 'after lunch');

    await repo.deleteSymptom(saved.id);
    all = await repo.symptoms();
    expect(all, isEmpty);
  });

  test('meal entries round-trip the foods list and flags', () async {
    await repo.logMeal(
      mealType: 'Dinner',
      foods: const ['rice bowl', 'grilled chicken'],
      glutenFree: false,
      ateOut: true,
      at: at(19),
    );
    final all = await repo.meals();
    expect(all, hasLength(1));
    expect(all.single.foods, ['rice bowl', 'grilled chicken']);
    expect(all.single.glutenFree, isFalse);
    expect(all.single.ateOut, isTrue);
  });

  test('medication entries round-trip and delete', () async {
    final saved = await repo.logMedication(
      name: 'Multivitamin',
      dose: '1 tablet',
      at: at(8),
    );
    var all = await repo.medications();
    expect(all, hasLength(1));
    expect(all.single.name, 'Multivitamin');
    expect(all.single.dose, '1 tablet');

    await repo.deleteMedication(saved.id);
    all = await repo.medications();
    expect(all, isEmpty);
  });

  test('entries come back newest first', () async {
    await repo.logSymptom(symptom: 'Fatigue', severity: 2, at: at(9));
    await repo.logSymptom(symptom: 'Headache', severity: 3, at: at(15));
    final all = await repo.symptoms();
    expect(all.map((e) => e.symptom), ['Headache', 'Fatigue']);
  });
}
