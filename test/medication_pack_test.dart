import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/features/medications/medication_schedule.dart';

void main() {
  late AppDatabase db;
  late LogRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = LogRepository(db);
  });

  tearDown(() => db.close());

  group('schedules', () {
    test('add, list, and delete a schedule', () async {
      final schedule = await repo.addMedicationSchedule(
        name: 'Midodrine',
        dose: '5 mg',
        times: ['13:00', '08:00'],
        glutenStatus: MedGlutenStatus.glutenFree,
      );
      expect(schedule.times, ['08:00', '13:00'], reason: 'times sort');

      final all = await repo.medicationSchedules();
      expect(all, hasLength(1));
      expect(all.single.glutenStatus, MedGlutenStatus.glutenFree);

      await repo.deleteMedicationSchedule(schedule.id);
      expect(await repo.medicationSchedules(), isEmpty);
    });

    test('schedule round-trips through backup dump and restore', () async {
      await repo.addMedicationSchedule(
        name: 'Fludrocortisone',
        dose: '0.1 mg',
        times: ['08:00'],
        glutenStatus: MedGlutenStatus.containsGluten,
      );
      final dump = await repo.dumpAllData();

      final db2 = AppDatabase(NativeDatabase.memory());
      final repo2 = LogRepository(db2);
      addTearDown(db2.close);
      await repo2.restoreAllData(dump);
      final restored = await repo2.medicationSchedules();
      expect(restored, hasLength(1));
      expect(restored.single.name, 'Fludrocortisone');
      expect(restored.single.glutenStatus, MedGlutenStatus.containsGluten);
    });
  });

  group('taken and skipped logging', () {
    test('status persists on medication entries', () async {
      await repo.logMedication(name: 'Midodrine', dose: '5 mg');
      await repo.logMedication(
        name: 'Midodrine',
        dose: '5 mg',
        status: 'skipped',
      );
      final meds = await repo.medications();
      expect(meds.map((m) => m.status), containsAll(['taken', 'skipped']));
    });
  });

  group('due list', () {
    final now = DateTime(2026, 11, 1, 10, 0);

    MedicationSchedule schedule(String name, List<String> times) =>
        MedicationSchedule(
          id: name,
          name: name,
          dose: '5 mg',
          times: times,
          glutenStatus: MedGlutenStatus.notChecked,
          active: true,
          createdAt: now,
        );

    MedicationEntry log(String name, String status, DateTime at) =>
        MedicationEntry(id: '$name$status', timestamp: at, name: name, dose: '5 mg', status: status);

    test('past dose with no log is due; later dose is upcoming', () {
      final doses = computeDueList(
        schedules: [schedule('Midodrine', ['08:00', '13:00'])],
        medicationLogs: const [],
        now: now,
      );
      expect(doses.map((d) => d.state), [
        DoseState.due,
        DoseState.upcoming,
      ]);
    });

    test('a matching taken log marks the dose taken', () {
      final doses = computeDueList(
        schedules: [schedule('Midodrine', ['08:00', '13:00'])],
        medicationLogs: [log('midodrine', 'taken', DateTime(2026, 11, 1, 8, 20))],
        now: now,
      );
      expect(doses.first.state, DoseState.taken);
      expect(doses.last.state, DoseState.upcoming);
    });

    test('a skipped log marks the dose skipped; inactive schedules skip', () {
      final inactive = MedicationSchedule(
        id: 'x',
        name: 'Old Med',
        dose: '',
        times: const ['08:00'],
        glutenStatus: MedGlutenStatus.notChecked,
        active: false,
        createdAt: now,
      );
      final doses = computeDueList(
        schedules: [schedule('Midodrine', ['08:00']), inactive],
        medicationLogs: [log('Midodrine', 'skipped', DateTime(2026, 11, 1, 8, 5))],
        now: now,
      );
      expect(doses, hasLength(1));
      expect(doses.single.state, DoseState.skipped);
    });
  });
}
