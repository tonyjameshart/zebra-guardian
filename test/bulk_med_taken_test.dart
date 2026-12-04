import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/medications/medication_schedule.dart';

/// Bulk mark-taken (owner request, 2026-12-04): one action logs
/// every scheduled dose that is due as taken — and only those.
void main() {
  late AppDatabase db;
  late LogRepository repo;

  // 10:00 on a fixed day: the 08:00 and 09:00 doses are due,
  // the 13:00 dose is still upcoming.
  final now = DateTime(2026, 11, 1, 10, 0);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = LogRepository(db);
  });

  tearDown(() => db.close());

  Future<void> seedSchedules() async {
    await repo.addMedicationSchedule(
      name: 'Midodrine',
      dose: '5 mg',
      times: ['08:00', '13:00'],
      glutenStatus: MedGlutenStatus.notChecked,
    );
    await repo.addMedicationSchedule(
      name: 'Fludrocortisone',
      dose: '0.1 mg',
      times: ['09:00'],
      glutenStatus: MedGlutenStatus.notChecked,
    );
  }

  Future<List<DueDose>> dueList() async => computeDueList(
        schedules: await repo.medicationSchedules(),
        medicationLogs: await repo.medications(),
        now: now,
      );

  test('logs every due dose as taken and returns the count', () async {
    await seedSchedules();
    final count = await repo.logAllDueMedicationsTaken(now: now);
    expect(count, 2);

    final meds = await repo.medications();
    expect(meds, hasLength(2));
    expect(meds.every((m) => m.status == 'taken'), isTrue);
    // Entries are stamped at their scheduled times, so each one
    // binds to its own dose in the due list.
    expect(
      meds.map((m) => m.timestamp),
      containsAll([DateTime(2026, 11, 1, 8, 0), DateTime(2026, 11, 1, 9, 0)]),
    );

    final states = {for (final d in await dueList()) d.scheduledAt.hour: d.state};
    expect(states[8], DoseState.taken);
    expect(states[9], DoseState.taken);
    expect(states[13], DoseState.upcoming);
  });

  test('never duplicates a dose already logged taken', () async {
    await seedSchedules();
    await repo.logMedication(
      name: 'Midodrine',
      dose: '5 mg',
      at: DateTime(2026, 11, 1, 8, 5),
    );
    final count = await repo.logAllDueMedicationsTaken(now: now);
    expect(count, 1, reason: 'only the Fludrocortisone dose was due');

    final meds = await repo.medications();
    expect(meds, hasLength(2));
    expect(
      meds.where((m) => m.name == 'Midodrine'),
      hasLength(1),
      reason: 'the taken dose was not logged a second time',
    );
  });

  test('a dose the user marked skipped stays skipped', () async {
    await seedSchedules();
    await repo.logMedication(
      name: 'Fludrocortisone',
      dose: '0.1 mg',
      status: 'skipped',
      at: DateTime(2026, 11, 1, 9, 2),
    );
    final count = await repo.logAllDueMedicationsTaken(now: now);
    expect(count, 1, reason: 'only the Midodrine dose was due');

    final fludro = (await repo.medications())
        .where((m) => m.name == 'Fludrocortisone')
        .toList();
    expect(fludro, hasLength(1));
    expect(fludro.single.status, 'skipped');
  });

  test('pressing again logs nothing', () async {
    await seedSchedules();
    expect(await repo.logAllDueMedicationsTaken(now: now), 2);
    expect(await repo.logAllDueMedicationsTaken(now: now), 0);
    expect(await repo.medications(), hasLength(2));
  });

  test('no schedules logs nothing', () async {
    expect(await repo.logAllDueMedicationsTaken(now: now), 0);
    expect(await repo.medications(), isEmpty);
  });
}
