import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/care/appointment.dart';
import 'package:zebra_guardian/features/care/care_team.dart';

/// Appointments + manual care-team entry (owner request,
/// 2026-12-09): Tony asked how to add appointments and care
/// providers and neither existed by hand.
void main() {
  late AppDatabase db;
  late LogRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = LogRepository(db);
  });

  tearDown(() => db.close());

  test('appointment add, update, delete round-trip', () async {
    final a = await repo.addAppointment(
      title: 'Echo',
      providerName: 'BHMG CVI Smithfield',
      startsAt: DateTime(2026, 12, 11, 7, 15),
      location: '41 Sanderson Rd',
    );
    var list = await repo.appointments();
    expect(list.single.title, 'Echo');
    expect(list.single.isUpcoming(DateTime(2026, 12, 9)), isTrue);

    await repo.updateAppointment(
      Appointment(
        id: a.id,
        title: 'Echo (rescheduled)',
        providerName: a.providerName,
        startsAt: DateTime(2026, 12, 18, 7, 15),
        location: a.location,
        notes: 'Bring medication list',
        createdAt: a.createdAt,
      ),
    );
    list = await repo.appointments();
    expect(list.single.title, 'Echo (rescheduled)');
    expect(list.single.notes, 'Bring medication list');

    await repo.deleteAppointment(a.id);
    expect(await repo.appointments(), isEmpty);
  });

  test('care provider can be added and edited by hand', () async {
    final m = await repo.addCareTeamMember(
      name: 'Martin Ventoso, MD',
      role: 'Gastroenterology',
    );
    await repo.updateCareTeamMember(
      CareTeamMember(
        id: m.id,
        name: m.name,
        role: m.role,
        contact: '401-555-0100',
        createdAt: m.createdAt,
      ),
    );
    final list = await repo.careTeamMembers();
    expect(list.single.name, 'Martin Ventoso, MD');
    expect(list.single.contact, '401-555-0100');
  });

  test('appointments ride the backup dump and restore', () async {
    await repo.addAppointment(
      title: 'Follow-up',
      providerName: 'Dr. Example',
      startsAt: DateTime(2027, 1, 5, 10),
    );
    final dump = await repo.dumpAllData();
    expect((dump['appointments'] as List).length, 1);

    final db2 = AppDatabase(NativeDatabase.memory());
    final repo2 = LogRepository(db2);
    await repo2.restoreAllData(dump);
    final restored = await repo2.appointments();
    expect(restored.single.title, 'Follow-up');
    expect(restored.single.providerName, 'Dr. Example');
    await db2.close();
  });
}
