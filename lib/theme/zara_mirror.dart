/// Zara's mirror logic: pure, deterministic mappings from what the
/// user just told the app (picked symptoms, a severity, a medication
/// dose's timing) to how Zara looks and poses in reply.
///
/// Zara is a companion who feels it with you. She mirrors the user's
/// own selections and logs only; she never diagnoses, never grades
/// the user, and is never frustrated AT the user. Her sad states read
/// as "in it with you" (she missed her dose too), never as
/// disappointment in the patient. That guardrail is deliberate and
/// load-bearing: do not add a scolding state here.
///
/// This file is UI-free on purpose so the mapping, the priority order
/// and the medication timing derivation are unit-testable without a
/// widget tree. ZaraAlive (zara_alive.dart) renders a [ZaraLook].
library;

import '../core/models/log_entries.dart';
import '../core/time_utils.dart';
import '../features/medications/medication_schedule.dart';

/// Zara's base states, set by the surface she appears on (a scan
/// verdict, a flare rest, or plain companionship).
enum ZaraMood {
  /// Calm default: breathing, blinking, the odd ear twitch.
  idle,

  /// Brief happy beat: a small hop and head lift. Used for the clean
  /// scan verdict and for a dose taken on time.
  celebrate,

  /// Brief careful beat: a small head tilt. Used for caution
  /// verdicts, including "contains" (Zara never celebrates those).
  caution,

  /// Sustained rest: eyes closed, head lowered. Set when a flare or
  /// a severity 3+ symptom has been logged today. Preempts every
  /// other state and every mirror cue while it is active.
  rest,
}

/// Which eyelid overlay Zara wears.
enum ZaraLids { none, droopy, squint, closed }

/// Which mouth overlay Zara wears (drawn over the baked-in smile on
/// an exact muzzle-tone patch, so the swap is invisible).
enum ZaraMouth { none, wavy, sad }

/// Which soft cheek tint Zara wears.
enum ZaraTint { none, flush, green }

/// Props and body overlays Zara can carry. Props stack where they do
/// not collide; the one collision rule is that [blanket] covers the
/// flank, so it suppresses [rashSpots].
enum ZaraProp {
  icePack,
  thermometer,
  hotWaterBottle,
  blanket,
  rashSpots,
  bandage,
  fogPuff,
  pillOrganizer,
}

/// Zara's fully resolved appearance for one moment: which overlays
/// show, at what strength, and which sustained pose she holds.
class ZaraLook {
  const ZaraLook({
    this.lids = ZaraLids.none,
    this.mouth = ZaraMouth.none,
    this.tint = ZaraTint.none,
    this.tintOpacity = 1,
    this.props = const {},
    this.propsOpacity = 1,
    this.headLowered = false,
    this.headSway = false,
    this.earsFlattened = false,
    this.earsDown = false,
  });

  final ZaraLids lids;
  final ZaraMouth mouth;
  final ZaraTint tint;

  /// Tint strength: severity 1-2 mirrors are subtle (0.5).
  final double tintOpacity;

  final Set<ZaraProp> props;

  /// Prop strength: severity 1-2 mirrors are subtle (0.7).
  final double propsOpacity;

  /// Sustained pose cues (severity 4-5, or the rest state).
  final bool headLowered;

  /// Dizziness: a slow, small, sustained head sway.
  final bool headSway;

  /// Headache: ears pressed flat.
  final bool earsFlattened;

  /// Fatigue, rest and missed doses: ears soft and down.
  final bool earsDown;
}

// ---------------------------------------------------------------------
// Symptom mirror
// ---------------------------------------------------------------------

/// Symptom families, matched by substring on the canonical English
/// symptom name (the value the app stores, in either UI language).
/// Anything unmatched, and anything where a visual would be
/// undignified (diarrhea, urgency, vomiting detail), falls back to
/// the generic unwell look: [_Family.generic].
enum _Family {
  fatigue,
  headache,
  abdominal,
  nausea,
  fever,
  chills,
  rash,
  jointPain,
  brainFog,
  dizziness,
  flushing,
  generic,
}

_Family _familyOf(String canonical) {
  final s = canonical.toLowerCase();
  if (s.contains('fatigue') || s.contains('exercise intolerance')) {
    return _Family.fatigue;
  }
  if (s.contains('headache') || s.contains('migraine')) {
    return _Family.headache;
  }
  if (s.contains('abdominal') || s.contains('bloating') || s.contains('cramp')) {
    return _Family.abdominal;
  }
  if (s.contains('nausea') || s.contains('vomiting')) return _Family.nausea;
  if (s.contains('fever')) return _Family.fever;
  if (s.contains('chill')) return _Family.chills;
  if (s.contains('rash') ||
      s.contains('hives') ||
      s.contains('itching') ||
      s.contains('skin')) {
    return _Family.rash;
  }
  if (s.contains('joint') ||
      s.contains('muscle pain') ||
      s.contains('bone pain') ||
      s.contains('back pain')) {
    return _Family.jointPain;
  }
  if (s.contains('brain fog')) return _Family.brainFog;
  if (s.contains('dizz') ||
      s.contains('lightheaded') ||
      s.contains('faint')) {
    return _Family.dizziness;
  }
  if (s.contains('flushing')) return _Family.flushing;
  return _Family.generic;
}

/// Resolves Zara's mirror look for the symptoms the user has picked
/// right now, at the severity they picked.
///
/// Priority and stacking rules (the mirror's contract):
/// * Rest preempts everything: [ZaraMood.rest] always wins, with
///   closed eyes and a lowered head, whatever is selected.
/// * Face parts resolve per component, highest priority first:
///   lids: headache squint, then rash squint, then the droopy lids
///   shared by fatigue, brain fog, dizziness and generic unwell;
///   mouth: wavy for nausea or abdominal, sad for a strong generic
///   unwell (severity 4+); tint: nausea green beats fever flush.
/// * Props stack freely, one exception: a blanket wrap covers the
///   flank, so rash spots hide under it.
/// * Severity bands scale intensity: 1-2 subtle (tints and props
///   faded, no lids, mouth or pose), 3 full face and props, 4-5 adds
///   the sustained pose (lowered head, sway, ear position).
/// * An empty selection is the plain idle look.
ZaraLook resolveZaraLook({
  required Set<String> symptoms,
  required int severity,
  ZaraMood mood = ZaraMood.idle,
}) {
  if (mood == ZaraMood.rest) {
    return const ZaraLook(
      lids: ZaraLids.closed,
      headLowered: true,
      earsDown: true,
    );
  }
  if (symptoms.isEmpty) return const ZaraLook();

  final families = symptoms.map(_familyOf).toSet();
  final subtle = severity <= 2;
  final full = severity >= 4;

  // Props first (they stack), then the blanket collision rule.
  final props = <ZaraProp>{
    if (families.contains(_Family.headache)) ZaraProp.icePack,
    if (families.contains(_Family.fever)) ZaraProp.thermometer,
    if (families.contains(_Family.abdominal)) ZaraProp.hotWaterBottle,
    if (families.contains(_Family.chills)) ZaraProp.blanket,
    if (families.contains(_Family.rash)) ZaraProp.rashSpots,
    if (families.contains(_Family.jointPain)) ZaraProp.bandage,
    if (families.contains(_Family.brainFog)) ZaraProp.fogPuff,
  };
  if (props.contains(ZaraProp.blanket)) props.remove(ZaraProp.rashSpots);

  // Tint: nausea green outranks fever/flushing flush.
  final tint = families.contains(_Family.nausea)
      ? ZaraTint.green
      : (families.contains(_Family.fever) ||
              families.contains(_Family.flushing))
          ? ZaraTint.flush
          : ZaraTint.none;

  if (subtle) {
    return ZaraLook(
      tint: tint,
      tintOpacity: 0.5,
      props: props,
      propsOpacity: 0.7,
    );
  }

  final lids = families.contains(_Family.headache) ||
          families.contains(_Family.rash)
      ? ZaraLids.squint
      : (families.contains(_Family.fatigue) ||
              families.contains(_Family.brainFog) ||
              families.contains(_Family.dizziness) ||
              families.contains(_Family.generic))
          ? ZaraLids.droopy
          : ZaraLids.none;

  final mouth = (families.contains(_Family.nausea) ||
          families.contains(_Family.abdominal))
      ? ZaraMouth.wavy
      : (full && families.contains(_Family.generic))
          ? ZaraMouth.sad
          : ZaraMouth.none;

  return ZaraLook(
    lids: lids,
    mouth: mouth,
    tint: tint,
    props: props,
    headLowered:
        full && families.contains(_Family.fatigue),
    headSway: full && families.contains(_Family.dizziness),
    earsFlattened: full && families.contains(_Family.headache),
    earsDown: full && families.contains(_Family.fatigue),
  );
}

// ---------------------------------------------------------------------
// Medication mirror
// ---------------------------------------------------------------------

/// How a dose's timing reads to Zara.
///
/// * [onTime]: logged within the app's own due window. Happy beat.
/// * [lateTaken]: logged after the window closed. A relieved,
///   sheepish middle state: taken is taken, and Zara is glad.
/// * [missed]: the due time passed with no dose logged. Zara is sad
///   WITH the user, never at them: she missed hers too.
/// * [none]: nothing to say (dose upcoming, skipped on purpose, or
///   no schedules at all). Skipped is a deliberate choice, often
///   clinician-directed, so it stays neutral by design.
enum ZaraMedTiming { onTime, lateTaken, missed, none }

/// The on-time window: a dose logged more than 90 minutes after
/// its scheduled time reads as late (but taken). This is a
/// lateness line, not a matcher — [computeDueList] binds a late
/// log to its dose until the next dose of the same medication (or
/// the end of the day), so a dose tapped Taken hours late still
/// counts as taken in the due list. Zara's day aggregate reads a
/// taken dose as on time; the single-dose read
/// ([zaraMedTimingFor]) keeps the late distinction.
const Duration kZaraMedOnTimeWindow = Duration(minutes: 90);

/// Timing for one dose. [takenAt] is when the dose was logged as
/// taken (null when it was not). A dose logged early, even before
/// the window opens, counts as on time: early is never punished.
ZaraMedTiming zaraMedTimingFor({
  required DateTime? scheduledAt,
  required DateTime? takenAt,
  required DateTime now,
}) {
  if (scheduledAt == null) {
    return takenAt == null ? ZaraMedTiming.none : ZaraMedTiming.onTime;
  }
  if (takenAt != null) {
    final lateBy = takenAt.difference(scheduledAt);
    return lateBy > kZaraMedOnTimeWindow
        ? ZaraMedTiming.lateTaken
        : ZaraMedTiming.onTime;
  }
  return now.isBefore(scheduledAt)
      ? ZaraMedTiming.none
      : ZaraMedTiming.missed;
}

/// The look Zara wears for a medication timing state. [missed] is
/// the sustained empathetic presence; the taken states are rendered
/// by ZaraAlive as a brief pill beat plus this expression.
ZaraLook zaraLookForMedTiming(ZaraMedTiming timing) {
  return switch (timing) {
    ZaraMedTiming.onTime => const ZaraLook(props: {ZaraProp.pillOrganizer}),
    ZaraMedTiming.lateTaken => const ZaraLook(
        lids: ZaraLids.droopy,
        props: {ZaraProp.pillOrganizer},
      ),
    ZaraMedTiming.missed => const ZaraLook(
        lids: ZaraLids.droopy,
        mouth: ZaraMouth.sad,
        props: {ZaraProp.pillOrganizer},
        earsDown: true,
      ),
    ZaraMedTiming.none => const ZaraLook(),
  };
}

/// Severity order for the day's med timing: the worst outcome wins.
const _zaraMedTimingRank = {
  ZaraMedTiming.none: 0,
  ZaraMedTiming.onTime: 1,
  ZaraMedTiming.lateTaken: 2,
  ZaraMedTiming.missed: 3,
};

/// Zara's timing read across a whole day, for the Today meds card:
/// the most urgent state wins (missed, then late, then on time).
///
/// A dose the app still shows as due counts as missed UNLESS a taken
/// log for the same medication exists later today outside the app's
/// matching window: the user did take it, just late, and Zara
/// believes them over the schedule grid.
ZaraMedTiming zaraTodayMedTiming({
  required List<DueDose> doses,
  required List<MedicationEntry> medicationLogs,
  required DateTime now,
}) {
  var result = ZaraMedTiming.none;
  void raise(ZaraMedTiming t) {
    if (_zaraMedTimingRank[t]! > _zaraMedTimingRank[result]!) result = t;
  }

  for (final dose in doses) {
    switch (dose.state) {
      case DoseState.taken:
        raise(ZaraMedTiming.onTime);
      case DoseState.due:
        final takenLate = medicationLogs.any(
          (e) =>
              e.status == 'taken' &&
              e.name.toLowerCase() == dose.schedule.name.toLowerCase() &&
              e.timestamp.difference(dose.scheduledAt) >
                  kZaraMedOnTimeWindow &&
              e.timestamp.day == dose.scheduledAt.day &&
              e.timestamp.month == dose.scheduledAt.month &&
              e.timestamp.year == dose.scheduledAt.year,
        );
        raise(takenLate ? ZaraMedTiming.lateTaken : ZaraMedTiming.missed);
      case DoseState.skipped:
      case DoseState.upcoming:
        break;
    }
  }
  return result;
}

/// Timing for a dose logged from the Medication Log page, where the
/// user types the medication name freely: match the name against
/// today's schedules (case-insensitive, as the app does) and read
/// the timing against the closest scheduled time. No matching
/// schedule means an unscheduled medication: taken is simply happy.
ZaraMedTiming zaraMedTimingForLog({
  required List<MedicationSchedule> schedules,
  required String name,
  required DateTime takenAt,
}) {
  DateTime? closest;
  var closestGap = const Duration(days: 365);
  for (final schedule in schedules) {
    if (!schedule.active) continue;
    if (schedule.name.toLowerCase() != name.toLowerCase()) continue;
    for (final time in schedule.times) {
      final parsed = parseHHMM(time);
      if (parsed == null) continue;
      final at = DateTime(
        takenAt.year,
        takenAt.month,
        takenAt.day,
        parsed.hour,
        parsed.minute,
      );
      final gap = takenAt.difference(at).abs();
      if (gap < closestGap) {
        closestGap = gap;
        closest = at;
      }
    }
  }
  return zaraMedTimingFor(
    scheduledAt: closest,
    takenAt: takenAt,
    now: takenAt,
  );
}
