import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/a11y.dart';
import '../../core/database/log_repository.dart';
import '../../core/models/log_entries.dart';
import '../../core/photos/photo_store.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';

/// The meal type a fresh meal form opens on, by time of day
/// (scenario test, 2026-12-06: dinner logged in the evening
/// defaulted to Lunch). The user can always change it; this only
/// stops the untouched default from mislabeling the meal.
String mealTypeForTime(DateTime now) {
  final hour = now.hour;
  if (hour < 11) return 'Breakfast';
  if (hour < 16) return 'Lunch';
  return 'Dinner';
}

/// Small helpers shared by the four per-type log pages (split out of
/// the old single LogPage, 2026-11-07). Each log type now has its own
/// page; these are the pieces every one of them used identically.

/// Scopes a severity picker (the 1–5 ChoiceChip rows on the
/// symptom and flare pages) to the demo's severity treatment: the
/// chosen level fills with the theme's severity mustard and its
/// label goes ink, while unselected levels keep the ordinary chip
/// look. Every other chip in the app selects in sage; severity is
/// the one picker the website demo commits to mustard, so the
/// override lives here, at the shared log helpers, rather than in
/// each page.
Widget severityChipScope(BuildContext context, {required Widget child}) {
  final theme = Theme.of(context);
  final tokens = context.tokens;
  return ChipTheme(
    data: theme.chipTheme.copyWith(
      selectedColor: tokens.severitySelected,
      checkmarkColor: tokens.onSeveritySelected,
      secondaryLabelStyle: TextStyle(
        color: tokens.onSeveritySelected,
        fontWeight: FontWeight.w600,
      ),
    ),
    child: child,
  );
}

/// Shows a log confirmation snackbar AND speaks it. The house rule
/// (lib/core/a11y.dart) is that outcomes are announced, not left to
/// a transient SnackBar a screen reader can miss; routing it
/// through this one helper is what makes Meal, Medication and
/// Vitals saves and errors spoken like Symptom and Flare already
/// were (accessibility pass 2026-11-09). Call sites guard `mounted`
/// after awaits exactly as the old page's private helper required.
void showLogSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  announceForScreenReader(context, message);
}

/// The log pages' time-of-day format: 12-hour with AM/PM, matching
/// the Today list ("2:30 PM").
String formatLogTime(DateTime t) {
  final hour12 = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final minute = t.minute.toString().padLeft(2, '0');
  final suffix = t.hour < 12 ? 'AM' : 'PM';
  return '$hour12:$minute $suffix';
}

/// The display name for a stored symptom entry: the feeling-well
/// entry shows its localized label; a snake_case canonical (the
/// conversational-capture parser's stored form, e.g. 'acid_reflux')
/// humanizes the way the Quick Note chips do ('Acid reflux');
/// every other name shows as stored (canonical English for pack
/// symptoms, the patient's own words for custom ones — the app's
/// standing rule).
String symptomDisplayName(AppStrings s, SymptomEntry entry) {
  if (entry.symptom == kFeelingWellSymptom) return s.feelingWellAction;
  final name = entry.symptom;
  if (!name.contains('_')) return name;
  final words = name.replaceAll('_', ' ');
  if (words.isEmpty) return name;
  return words[0].toUpperCase() + words.substring(1);
}

/// The severity line for a stored entry: the word and the count
/// ("Moderate · severity 3 of 5"). Severity 0 gets its own word —
/// severityWord(0) would clamp to "Mild", which is wrong for the
/// feeling-well entry.
String symptomSeverityLine(AppStrings s, SymptomEntry entry) {
  final word = entry.severity == 0
      ? s.severityNoneWord
      : s.severityWord(entry.severity);
  return '$word · ${s.severityOf(entry.severity)}';
}

/// A symptom save that failed (owner request, 2026-12-04): the
/// failure is shown, with its reason — never a silent drop. Before
/// this, the save paths had no error handling at all, so any throw
/// (photo store, database) left no record and no message.
Future<void> showSymptomSaveErrorDialog(BuildContext context, String reason) {
  final s = context.strings;
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(s.symptomSaveFailedTitle),
      content: Text(s.symptomSaveFailedMessage(reason)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(s.doneAction),
        ),
      ],
    ),
  );
}

/// Stores pending photo bytes through the photo store and returns
/// the new photo id, or null when there is no photo or the store
/// is unavailable. Called only from save handlers: attaching is
/// staging, saving is the commit.
Future<String?> storePendingLogPhoto(
  LogRepository repository,
  Uint8List? bytes,
) async {
  if (bytes == null) return null;
  final stored = await PhotoStore(repository).savePhoto(bytes);
  return stored?.id;
}

/// Reads the `guided_mode` setting once, the way the old LogPage did
/// on init: guided chrome appears when the stored value is 'true'.
Future<bool> loadGuidedMode(LogRepository repository) async {
  final value = await repository.getSetting('guided_mode');
  return value == 'true';
}

/// Previously logged symptoms that are not in [listedSymptoms],
/// most recent first, up to 12, de-duplicated case-insensitively.
/// [historySymptoms] is the logged symptom history, most recent
/// first (the order `LogRepository.watchSymptoms` yields). This is
/// the "logged before" resurfacing (T2, scope §4.5): a symptom
/// logged under a pack that is now toggled off is not in the merged
/// chip list, so it comes back here as a one-tap chip instead of
/// disappearing. Logs never move and never disappear.
List<String> previousUnlistedSymptoms({
  required List<String> listedSymptoms,
  required List<String> historySymptoms,
}) {
  final listed = listedSymptoms.map((s) => s.toLowerCase()).toSet();
  final seen = <String>{};
  final result = <String>[];
  for (final symptom in historySymptoms) {
    if (listed.contains(symptom.toLowerCase())) continue;
    if (seen.add(symptom.toLowerCase())) result.add(symptom);
    if (result.length >= 12) break;
  }
  return result;
}


/// Body-site / sensation display labels (v34). Stored values
/// stay canonical English keys; labels localize.
String bodySiteLabel(String key, AppLanguage language) {
  const en = {
    'head': 'Head',
    'neck_shoulders': 'Neck/shoulders',
    'chest': 'Chest',
    'abdomen': 'Abdomen',
    'back': 'Back',
    'joints': 'Joints',
    'arms_hands': 'Arms/hands',
    'legs_feet': 'Legs/feet',
    'skin': 'Skin',
    'whole_body': 'Whole body',
  };
  const es = {
    'head': 'Cabeza',
    'neck_shoulders': 'Cuello/hombros',
    'chest': 'Pecho',
    'abdomen': 'Abdomen',
    'back': 'Espalda',
    'joints': 'Articulaciones',
    'arms_hands': 'Brazos/manos',
    'legs_feet': 'Piernas/pies',
    'skin': 'Piel',
    'whole_body': 'Todo el cuerpo',
  };
  return (language == AppLanguage.spanish ? es : en)[key] ?? key;
}

String sensationLabel(String key, AppLanguage language) {
  const en = {
    'aching': 'Aching',
    'burning': 'Burning',
    'sharp': 'Sharp',
    'shooting': 'Shooting',
    'stabbing': 'Stabbing',
    'throbbing': 'Throbbing',
    'numb': 'Numb',
    'tingling': 'Tingling',
  };
  const es = {
    'aching': 'Dolor sordo',
    'burning': 'Ardor',
    'sharp': 'Agudo',
    'shooting': 'Fulminante',
    'stabbing': 'Punzante',
    'throbbing': 'Pulsátil',
    'numb': 'Entumecido',
    'tingling': 'Hormigueo',
  };
  return (language == AppLanguage.spanish ? es : en)[key] ?? key;
}
