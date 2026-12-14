import 'log_entries.dart';

/// Renders an entry's correction audit trail (schema v15,
/// 2026-12-13) in one language, from the canonical stored
/// field keys and values. One formatter for the app UI
/// (AppStrings) and the printed reports (ReportStrings), so
/// the note reads the same everywhere it is shown.
///
/// Form: "Corrected 2026-12-13: severity 2/5 -> 5/5; notes
/// "after lunch" -> "before lunch" (typed the wrong meal)).
/// One line per correction, oldest first; '' when the entry
/// was never corrected. The user's own note is verbatim.
String formatCorrections(
  List<LogCorrection> corrections, {
  required bool spanish,
}) {
  if (corrections.isEmpty) return '';
  return [
    for (final correction in corrections)
      _formatOne(correction, spanish: spanish),
  ].join('\n');
}

String _formatOne(LogCorrection correction, {required bool spanish}) {
  final at = correction.at.toLocal();
  final date =
      '${at.year}-${at.month.toString().padLeft(2, '0')}-'
      '${at.day.toString().padLeft(2, '0')}';
  final changes = [
    for (final change in correction.changes)
      '${_fieldLabel(change.field, spanish)} '
          '${_valueLabel(change.field, change.from, spanish)} -> '
          '${_valueLabel(change.field, change.to, spanish)}',
  ].join('; ');
  final head = spanish ? 'Corregido el $date' : 'Corrected $date';
  final body = changes.isEmpty ? head : '$head: $changes';
  return correction.note.isEmpty ? body : '$body (${correction.note})';
}

String _fieldLabel(String field, bool spanish) => switch (field) {
  'symptom' => spanish ? 'síntoma' : 'symptom',
  'severity' => spanish ? 'gravedad' : 'severity',
  'notes' => spanish ? 'notas' : 'notes',
  'mealType' => spanish ? 'comida' : 'meal',
  'foods' => spanish ? 'alimentos' : 'foods',
  'glutenFree' => spanish ? 'sin gluten' : 'gluten-free',
  'ateOut' => spanish ? 'comió fuera' : 'ate out',
  'name' => spanish ? 'nombre' : 'name',
  'dose' => spanish ? 'dosis' : 'dose',
  'status' => spanish ? 'estado' : 'status',
  'level' => spanish ? 'nivel de dolor' : 'pain level',
  'type' => spanish ? 'tipo de Bristol' : 'Bristol type',
  'color' => 'color',
  'position' => spanish ? 'posición' : 'position',
  'heartRate' => spanish ? 'frecuencia cardíaca' : 'heart rate',
  'systolic' => spanish ? 'sistólica' : 'systolic',
  'diastolic' => spanish ? 'diastólica' : 'diastolic',
  _ => field,
};

String _valueLabel(String field, String value, bool spanish) {
  if (value.isEmpty) return spanish ? '(vacío)' : '(empty)';
  return switch (field) {
    'severity' => '$value/5',
    'level' => '$value/10',
    'type' => '$value/7',
    'glutenFree' || 'ateOut' => switch (value) {
      'true' => spanish ? 'sí' : 'yes',
      'false' => 'no',
      _ => value,
    },
    'status' => switch (value) {
      'taken' => spanish ? 'tomado' : 'taken',
      'skipped' => spanish ? 'omitido' : 'skipped',
      _ => value,
    },
    'mealType' => _mealTypeLabel(value, spanish),
    'color' => _stoolColorLabel(value, spanish),
    'position' => _positionLabel(value, spanish),
    'notes' => '"$value"',
    _ => value,
  };
}

String _mealTypeLabel(String canonical, bool spanish) {
  const types = ['Breakfast', 'Lunch', 'Dinner', 'Snack'];
  const es = ['Desayuno', 'Almuerzo', 'Cena', 'Merienda'];
  final i = types.indexOf(canonical);
  if (i < 0) return canonical;
  return spanish ? es[i] : types[i];
}

String _stoolColorLabel(String key, bool spanish) {
  const en = [
    'Khaki',
    'Yellowish',
    'Light brown',
    'Classic brown',
    'Dark brown',
    'Olive / brown-green',
    'Deep green',
    'Red',
    'Black',
  ];
  const es = [
    'Caqui',
    'Amarillento',
    'Marrón claro',
    'Marrón clásico',
    'Marrón oscuro',
    'Verde oliva',
    'Verde oscuro',
    'Rojo',
    'Negro',
  ];
  final i = kStoolColorKeys.indexOf(key);
  if (i < 0) return key;
  return spanish ? es[i] : en[i];
}

String _positionLabel(String canonical, bool spanish) {
  const en = ['Lying', 'Sitting', 'Standing'];
  const es = ['Acostado', 'Sentado', 'De pie'];
  final i = en.indexOf(canonical);
  if (i < 0) return canonical;
  return spanish ? es[i] : en[i];
}
