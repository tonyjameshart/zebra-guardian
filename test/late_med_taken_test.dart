import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/core/models/log_entries.dart';
import 'package:zebra_guardian/features/medications/medication_schedule.dart';

/// Late-Taken fix (2026-12-06): a dose tapped Taken hours late
/// must clear. The old +-90 minute matcher left it "due", so the
/// same dose could be logged again as a duplicate. The fix widens
/// only the match window — until the next dose of the same
/// medication, or the end of the day — and the tap still stores
/// the actual tap time, never the scheduled time (unlike the bulk
/// mark-taken, which stamps at the scheduled time).
void main() {
  late AppDatabase db;
  late LogRepository repo;

  // 13:00 on a fixed day: an 08:00 dose tapped now is five hours late.
  final now = DateTime(2026, 11, 1, 13, 0);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = LogRepository(db);
  });

  tearDown(() => db.close());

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
      MedicationEntry(
        id: '$name$status${at.hour}${at.minute}',
        timestamp: at,
        name: name,
        dose: '5 mg',
        status: status,
      );

  Future<List<DueDose>> dueList({DateTime? at}) async => computeDueList(
        schedules: await repo.medicationSchedules(),
        medicationLogs: await repo.medications(),
        now: at ?? now,
      );

  Future<void> seedMidodrine(List<String> times) async {
    await repo.addMedicationSchedule(
      name: 'Midodrine',
      dose: '5 mg',
      times: times,
      glutenStatus: MedGlutenStatus.notChecked,
    );
  }

  test('a Taken tap five hours late clears the dose', () async {
    await seedMidodrine(['08:00']);
    // The tap: logMedication with no `at` stamps the tap time,
    // exactly what the meds page does — here at 13:00.
    await repo.logMedication(
      name: 'Midodrine',
      dose: '5 mg',
      at: DateTime(2026, 11, 1, 13, 0),
    );

    final doses = await dueList();
    expect(doses, hasLength(1));
    expect(doses.single.state, DoseState.taken);
  });

  test('a late tap leaves no duplicate due entry', () async {
    await seedMidodrine(['08:00', '20:00']);
    await repo.logMedication(
      name: 'Midodrine',
      dose: '5 mg',
      at: DateTime(2026, 11, 1, 13, 0),
    );
    // Tap again, as the old bug allowed: the dose was still "due".
    await repo.logMedication(
      name: 'Midodrine',
      dose: '5 mg',
      at: DateTime(2026, 11, 1, 13, 5),
    );

    final doses = await dueList();
    expect(doses, hasLength(2), reason: 'one row per scheduled dose');
    expect(doses.first.state, DoseState.taken);
    expect(doses.last.state, DoseState.upcoming);
    expect(
      doses.where((d) => d.state == DoseState.due),
      isEmpty,
      reason: 'the late-tapped dose is not due again',
    );
  });

  test('the stored log keeps the actual tap time, not the scheduled time',
      () async {
    await seedMidodrine(['08:00']);
    final saved = await repo.logMedication(
      name: 'Midodrine',
      dose: '5 mg',
      at: DateTime(2026, 11, 1, 13, 0),
    );

    // The fix must not re-stamp the log at the scheduled time
    // the way the bulk mark-taken does.
    expect(saved.timestamp, DateTime(2026, 11, 1, 13, 0));
    final stored = await repo.medications();
    expect(stored.single.timestamp, DateTime(2026, 11, 1, 13, 0));

    // ...and the 13:00 log still binds to the 08:00 dose.
    final doses = await dueList();
    expect(doses.single.state, DoseState.taken);
  });

  test('a log hours after a dose but before the next one binds to the earlier dose',
      () {
    final doses = computeDueList(
      schedules: [schedule('Midodrine', ['08:00', '20:00'])],
      medicationLogs: [
        log('Midodrine', 'taken', DateTime(2026, 11, 1, 13, 0)),
      ],
      now: now,
    );
    expect(doses.first.state, DoseState.taken);
    expect(doses.last.state, DoseState.upcoming);
  });

  test('a log between two doses binds to the nearer one', () {
    // 19:00 is early for the 20:00 dose, not a late log for 08:00.
    final doses = computeDueList(
      schedules: [schedule('Midodrine', ['08:00', '20:00'])],
      medicationLogs: [
        log('Midodrine', 'taken', DateTime(2026, 11, 1, 19, 0)),
      ],
      now: DateTime(2026, 11, 1, 19, 30),
    );
    expect(doses.first.state, DoseState.due);
    expect(doses.last.state, DoseState.taken);
  });

  test('a log more than 90 minutes before the first dose binds to nothing',
      () {
    final doses = computeDueList(
      schedules: [schedule('Midodrine', ['08:00'])],
      medicationLogs: [
        log('Midodrine', 'taken', DateTime(2026, 11, 1, 2, 0)),
      ],
      now: now,
    );
    expect(doses.single.state, DoseState.due);
  });

  // Explicit scheduled-dose binding (2026-12-13): a Taken tap
  // on a due-list row carries that dose's scheduled time, so a
  // tap more than 90 minutes late binds to its own dose even
  // when it is nearer the next dose — the case the closeness
  // guess got wrong, leaving the tapped dose due for a
  // duplicate tap.
  test('Taken >90 min late binds to its scheduled dose, not the next',
      () async {
    await seedMidodrine(['08:00', '12:00']);
    // 11:00 is 3 hours late for 08:00 and 1 hour early for
    // 12:00: closeness alone would bind it to 12:00.
    await repo.logMedication(
      name: 'Midodrine',
      dose: '5 mg',
      at: DateTime(2026, 11, 1, 11, 0),
      scheduledFor: DateTime(2026, 11, 1, 8, 0),
    );
    final doses = await dueList(at: DateTime(2026, 11, 1, 11, 0));
    expect(doses.first.state, DoseState.taken);
    expect(doses.last.state, DoseState.upcoming);
    expect(doses.where((d) => d.state == DoseState.due), isEmpty);
    // The stored log keeps the actual tap time.
    expect(
      (await repo.medications()).single.timestamp,
      DateTime(2026, 11, 1, 11, 0),
    );
  });

  test('on-time Taken binds to its scheduled dose', () async {
    await seedMidodrine(['08:00', '12:00']);
    await repo.logMedication(
      name: 'Midodrine',
      dose: '5 mg',
      at: DateTime(2026, 11, 1, 8, 5),
      scheduledFor: DateTime(2026, 11, 1, 8, 0),
    );
    final doses = await dueList(at: DateTime(2026, 11, 1, 8, 30));
    expect(doses.first.state, DoseState.taken);
    expect(doses.last.state, DoseState.upcoming);
  });

  test('tapping the same late dose twice logs once, no due remains',
      () async {
    await seedMidodrine(['08:00', '12:00']);
    final first = await repo.logMedication(
      name: 'Midodrine',
      dose: '5 mg',
      at: DateTime(2026, 11, 1, 11, 0),
      scheduledFor: DateTime(2026, 11, 1, 8, 0),
    );
    final second = await repo.logMedication(
      name: 'Midodrine',
      dose: '5 mg',
      at: DateTime(2026, 11, 1, 11, 1),
      scheduledFor: DateTime(2026, 11, 1, 8, 0),
    );
    expect(second.id, first.id);
    expect(await repo.medications(), hasLength(1));
    final doses = await dueList(at: DateTime(2026, 11, 1, 11, 5));
    expect(doses.first.state, DoseState.taken);
    expect(doses.where((d) => d.state == DoseState.due), isEmpty);
  });

  test('a late skip also binds to its dose', () {
    final doses = computeDueList(
      schedules: [schedule('Midodrine', ['08:00'])],
      medicationLogs: [
        log('Midodrine', 'skipped', DateTime(2026, 11, 1, 13, 0)),
      ],
      now: now,
    );
    expect(doses.single.state, DoseState.skipped);
  });
}
