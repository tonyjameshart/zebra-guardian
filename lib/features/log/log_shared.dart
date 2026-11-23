import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/a11y.dart';
import '../../core/database/log_repository.dart';
import '../../core/photos/photo_store.dart';

/// Small helpers shared by the four per-type log pages (split out of
/// the old single LogPage, 2026-11-07). Each log type now has its own
/// page; these are the pieces every one of them used identically.

/// Shows a log confirmation snackbar AND speaks it. The house rule
/// (lib/core/a11y.dart) is that outcomes are announced, not left to
/// a transient SnackBar a screen reader can miss; routing it
/// through this one helper is what makes Meal, Medication and
/// Vitals saves and errors spoken like Symptom and Flare already
/// were (accessibility pass 2026-11-09). Call sites guard `mounted`
/// after awaits exactly as the old page's private helper required.
void showLogSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
  announceForScreenReader(context, message);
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
