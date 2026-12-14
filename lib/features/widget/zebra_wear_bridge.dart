import 'package:flutter/services.dart';

import '../../core/database/log_repository.dart';
import '../../features/medications/medication_schedule.dart';
import 'zebra_widget_data.dart';

/// Drains quick-log actions sent from the watch.
///
/// The watch sends payload ids on the Wear Data Layer
/// (`meal_gf`, `med_taken`, `open_log`, `open_voice`); the phone-side
/// listener service queues them, and this bridge applies them through
/// the repository on app start and resume. Applying an action is
/// deliberately conservative:
///
/// * `meal_gf` — a gluten-free meal, meal type from the time of day,
///   no foods, note "Watch quick log". Easy to edit or delete later.
/// * `med_taken` — the first due/upcoming dose in today's due list,
///   logged taken under its real scheduled name and dose. If nothing
///   is due, nothing is logged.
/// * `open_log` / `open_voice` — never write anything; they return a
///   tile so the shell can navigate to the Log page (voice starts
///   dictation there). Severity and words are not guessed.
abstract final class ZebraWearBridge {
  static const _channel = MethodChannel('zebraguardian/wear');

  /// Applies every queued watch action. Returns the tile to navigate
  /// to when an action asked to open a page, otherwise null.
  static Future<ZebraWidgetTile?> drain(LogRepository repository) async {
    final List<dynamic> pending;
    try {
      pending = await _channel.invokeMethod<List<dynamic>>(
            'takePendingQuickLogs',
          ) ??
          const [];
    } on MissingPluginException {
      return null;
    }
    ZebraWidgetTile? navigate;
    for (final raw in pending) {
      // Queue entries are "millis:payload" (see ZgWearListenerService);
      // strip the timestamp prefix before switching on the payload.
      final payload = (raw as String).split(':').last;
      switch (payload) {
        case 'meal_gf':
          await repository.logMeal(
            mealType: _mealTypeFor(DateTime.now()),
            foods: const [],
            glutenFree: true,
            ateOut: false,
            notes: 'Watch quick log',
          );
        case 'med_taken':
          final today = await repository.watchTodayData().first;
          for (final dose in today.dueDoses) {
            if (dose.state == DoseState.due ||
                dose.state == DoseState.upcoming) {
              await repository.logMedication(
                name: dose.schedule.name,
                dose: dose.schedule.dose,
                status: 'taken',
                notes: 'Watch quick log',
                scheduledFor: dose.scheduledAt,
              );
              break;
            }
          }
        case 'open_log':
        case 'open_voice':
          navigate = ZebraWidgetTiles.fromTap(
            Uri.parse('zebraguardian://log'),
          );
      }
    }
    return navigate;
  }

  static String _mealTypeFor(DateTime t) => switch (t.hour) {
        >= 5 && < 11 => 'Breakfast',
        >= 11 && < 16 => 'Lunch',
        >= 16 && < 22 => 'Dinner',
        _ => 'Snack',
      };
}
