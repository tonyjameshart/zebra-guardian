/// Blood-pressure cuff photo parsing (v17 change set 2): reads the
/// recognized text lines of a cuff display photo into a prefill for
/// the vitals form. The numbers are a suggestion the user checks
/// before saving, never a saved reading on their own.
///
/// Strategy: labeled values win ("SYS 128", "DIA 84", "PULSE 72" in
/// any of the common label spellings). Without labels, the reading
/// is inferred from the plausible values on the display: the largest
/// plausible value is the systolic (70-250), the next plausible one
/// below it is the diastolic (40-150), and a remaining plausible one
/// is the heart rate (30-220). A parse with nothing plausible is
/// weak, and the caller says so instead of prefilling guesses.
library;

class CuffReading {
  const CuffReading({
    this.systolic,
    this.diastolic,
    this.heartRate,
    required this.weak,
  });

  final int? systolic;
  final int? diastolic;
  final int? heartRate;

  /// True when no value could be anchored confidently (nothing
  /// plausible found, or only a single unlabeled number).
  final bool weak;

  bool get isEmpty =>
      systolic == null && diastolic == null && heartRate == null;
}

final _labeled = RegExp(
  r'\b(sys|systolic|dia|diastolic|pulse|pul|hr|heart\s*rate)\b[:\s]*(\d{2,3})',
  caseSensitive: false,
);

final _number = RegExp(r'\b(\d{2,3})\b');

CuffReading parseCuffReading(List<String> lines) {
  int? systolic;
  int? diastolic;
  int? heartRate;

  for (final line in lines) {
    for (final match in _labeled.allMatches(line)) {
      final label = match.group(1)!.toLowerCase();
      final value = int.parse(match.group(2)!);
      if (label.startsWith('sys')) {
        systolic ??= value;
      } else if (label.startsWith('dia')) {
        diastolic ??= value;
      } else {
        heartRate ??= value;
      }
    }
  }

  if (systolic != null && diastolic != null) {
    // Labels anchored the pressure; pick up a heart rate from any
    // remaining plausible bare number when one is labeled or alone.
    if (heartRate == null) {
      for (final line in lines) {
        for (final match in _number.allMatches(line)) {
          final value = int.parse(match.group(1)!);
          if (value != systolic &&
              value != diastolic &&
              value >= 30 &&
              value <= 220) {
            heartRate = value;
            break;
          }
        }
        if (heartRate != null) break;
      }
    }
    return CuffReading(
      systolic: systolic,
      diastolic: diastolic,
      heartRate: heartRate,
      weak: false,
    );
  }

  // Unlabeled: gather plausible display values in reading order.
  final values = <int>[];
  for (final line in lines) {
    for (final match in _number.allMatches(line)) {
      final value = int.parse(match.group(1)!);
      if (value >= 30 && value <= 250 && !values.contains(value)) {
        values.add(value);
      }
    }
  }
  if (values.isEmpty) return const CuffReading(weak: true);

  final sorted = [...values]..sort((a, b) => b.compareTo(a));
  final sys = sorted.first >= 70 ? sorted.first : null;
  int? dia;
  int? hr = heartRate;
  for (final value in sorted.skip(1)) {
    if (dia == null && sys != null && value < sys && value >= 40 && value <= 150) {
      dia = value;
    } else if (hr == null && value >= 30 && value <= 220) {
      hr = value;
    }
  }
  final weak = sys == null || dia == null;
  return CuffReading(
    systolic: sys,
    diastolic: dia,
    heartRate: hr,
    weak: weak,
  );
}
