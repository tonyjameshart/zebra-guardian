/// The medication pack: scheduled medications with times of day, a
/// due list, taken and skipped logging, and a per-medication
/// gluten-status flag (label information the user records, following
/// the GG_PRO medication module's shape, reimplemented for this app).
library;

import '../../core/models/log_entries.dart';
import '../../core/time_utils.dart';

/// What the label check on a medication says, as recorded by the user.
/// This is the user's own record of what they verified with the
/// pharmacist or the package; the app does not verify medications.
enum MedGlutenStatus {
  notChecked('not_checked', 'Not checked', 'Sin revisar'),
  glutenFree('gluten_free', 'Gluten-free (verified)', 'Sin gluten (verificado)'),
  containsGluten('contains_gluten', 'Contains gluten', 'Contiene gluten'),
  unknownSource(
    'unknown_source',
    'Maker would not confirm',
    'El fabricante no lo confirmó',
  );

  const MedGlutenStatus(this.storageKey, this.label, this.labelEs);

  final String storageKey;
  final String label;

  /// Spanish display label (v16). The stored value is [storageKey]
  /// in both languages.
  final String labelEs;

  String displayLabel(bool spanish) => spanish ? labelEs : label;

  static MedGlutenStatus fromStorage(String? key) {
    for (final s in MedGlutenStatus.values) {
      if (s.storageKey == key) return s;
    }
    return MedGlutenStatus.notChecked;
  }
}

/// A scheduled medication: name, dose, and the times of day it is due
/// ("08:00", "20:00"). Schedules live in the encrypted store.
class MedicationSchedule {
  const MedicationSchedule({
    required this.id,
    required this.name,
    required this.dose,
    required this.times,
    required this.glutenStatus,
    required this.active,
    required this.createdAt,
    this.photoId,
  });

  final String id;
  final String name;
  final String dose;

  /// Times of day, "HH:mm" 24-hour strings, sorted.
  final List<String> times;
  final MedGlutenStatus glutenStatus;
  final bool active;
  final DateTime createdAt;

  /// Attached photo id (schema v9): a bottle label photo kept with
  /// the medication at import, when the user chose to keep one.
  final String? photoId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'dose': dose,
        'times': times,
        'glutenStatus': glutenStatus.storageKey,
        'active': active,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'photoId': photoId,
      };

  factory MedicationSchedule.fromJson(Map<String, dynamic> json) =>
      MedicationSchedule(
        id: json['id'] as String,
        name: json['name'] as String,
        dose: (json['dose'] as String?) ?? '',
        times: ((json['times'] as List?) ?? const []).cast<String>(),
        glutenStatus: MedGlutenStatus.fromStorage(
          json['glutenStatus'] as String?,
        ),
        active: (json['active'] as bool?) ?? true,
        createdAt: DateTime.parse(json['createdAt'] as String),
        photoId: json['photoId'] as String?,
      );
}

/// Whether a due dose was taken, skipped, is due now, or is upcoming.
enum DoseState { taken, skipped, due, upcoming }

/// One scheduled dose on one day, with its state.
class DueDose {
  const DueDose({
    required this.schedule,
    required this.scheduledAt,
    required this.state,
  });

  final MedicationSchedule schedule;
  final DateTime scheduledAt;
  final DoseState state;

  String get label =>
      '${schedule.name}${schedule.dose.isEmpty ? '' : ' ${schedule.dose}'}';
}

/// Computes today's due list from schedules and the medication log.
///
/// A log entry binds to one scheduled dose of the same medication
/// (name, case-insensitive). A log tapped on a due-list row
/// carries that dose's scheduled time ([MedicationEntry.scheduledFor])
/// and binds to exactly that dose, however late the tap — the
/// stored log keeps the actual tap time (2026-12-13). Any other
/// log binds to the dose whose scheduled time is closest to the
/// log time, among the doses whose match window contains it. A
/// dose's match window runs from 90 minutes before its scheduled
/// time until the next dose of the same medication — or the end
/// of the day for the last dose. A dose whose time has passed
/// with no bound log is "due"; a later dose is "upcoming".
/// Pure and deterministic, so it is fully unit-testable.
List<DueDose> computeDueList({
  required List<MedicationSchedule> schedules,
  required List<MedicationEntry> medicationLogs,
  required DateTime now,
}) {
  final endOfDay = DateTime(now.year, now.month, now.day).add(
    const Duration(days: 1),
  );

  // Today's doses. Each dose's match window ends at the next dose
  // of the same medication, so a late log can only ever bind to
  // the dose it is closest to — one tap never clears two doses.
  final slots = <_DoseSlot>[];
  for (final schedule in schedules) {
    if (!schedule.active) continue;
    for (final time in schedule.times) {
      final parsed = parseHHMM(time);
      // Out-of-range times ("25:99") parse to null and are skipped
      // here: they never reach the DateTime below, which would
      // silently wrap the overflow into a real (wrong) time.
      if (parsed == null) continue;
      final scheduledAt =
          DateTime(now.year, now.month, now.day, parsed.hour, parsed.minute);
      slots.add(_DoseSlot(schedule: schedule, scheduledAt: scheduledAt));
    }
  }
  for (final slot in slots) {
    DateTime? next;
    for (final other in slots) {
      if (other.schedule.name.toLowerCase() !=
          slot.schedule.name.toLowerCase()) {
        continue;
      }
      if (other.scheduledAt.isAfter(slot.scheduledAt) &&
          (next == null || other.scheduledAt.isBefore(next))) {
        next = other.scheduledAt;
      }
    }
    slot.windowEnd = next ?? endOfDay;
  }

  // Bind each log to at most one dose: the closest scheduled time
  // whose window contains the log (ties go to the earlier dose).
  // A log more than 90 minutes before the first dose binds to
  // nothing — it is not a dose of today.
  final bound = <_DoseSlot, List<MedicationEntry>>{};
  for (final entry in medicationLogs) {
    // Tapped on a due-list row: binds to that dose exactly,
    // even when the tap is nearer the next dose than its own.
    final scheduledFor = entry.scheduledFor;
    if (scheduledFor != null) {
      for (final slot in slots) {
        if (entry.name.toLowerCase() ==
                slot.schedule.name.toLowerCase() &&
            slot.scheduledAt.isAtSameMomentAs(scheduledFor)) {
          bound.putIfAbsent(slot, () => []).add(entry);
          break;
        }
      }
      continue;
    }
    _DoseSlot? best;
    Duration? bestGap;
    for (final slot in slots) {
      if (entry.name.toLowerCase() != slot.schedule.name.toLowerCase()) {
        continue;
      }
      final windowStart =
          slot.scheduledAt.subtract(const Duration(minutes: 90));
      if (entry.timestamp.isBefore(windowStart) ||
          !entry.timestamp.isBefore(slot.windowEnd)) {
        continue;
      }
      final gap = entry.timestamp.difference(slot.scheduledAt).abs();
      if (best == null ||
          gap < bestGap! ||
          (gap == bestGap && slot.scheduledAt.isBefore(best.scheduledAt))) {
        best = slot;
        bestGap = gap;
      }
    }
    if (best != null) {
      bound.putIfAbsent(best, () => []).add(entry);
    }
  }

  final doses = <DueDose>[];
  for (final slot in slots) {
    final entries = bound[slot] ?? const <MedicationEntry>[];
    final DoseState state;
    if (entries.any((entry) => entry.status == 'taken')) {
      state = DoseState.taken;
    } else if (entries.any((entry) => entry.status == 'skipped')) {
      state = DoseState.skipped;
    } else if (slot.scheduledAt.isAfter(now)) {
      state = DoseState.upcoming;
    } else {
      state = DoseState.due;
    }
    doses.add(
      DueDose(
        schedule: slot.schedule,
        scheduledAt: slot.scheduledAt,
        state: state,
      ),
    );
  }
  doses.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
  return doses;
}

/// One scheduled dose plus the end of its match window, for
/// [computeDueList]'s log binding.
class _DoseSlot {
  _DoseSlot({required this.schedule, required this.scheduledAt});

  final MedicationSchedule schedule;
  final DateTime scheduledAt;

  /// The next dose of the same medication, or the end of the day.
  late DateTime windowEnd;
}
