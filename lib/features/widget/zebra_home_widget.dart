import 'package:home_widget/home_widget.dart';

import '../../core/database/log_repository.dart';
import '../../features/medications/medication_schedule.dart';
import 'zebra_widget_data.dart';

/// Flutter side of the 2x2 home-screen widget.
///
/// Requires the `home_widget` package (integration step 1 in
/// ../README.md). Publishes the widget's two dynamic values and exposes
/// tile taps as a stream of [ZebraWidgetTile]s for the existing
/// HomeShell navigation to consume.
///
/// Both values come from APIs the app already has:
/// * Streak: `LogRepository.meals()` — meals logged as not gluten-free
///   are slips; the count is [daysSinceLastSlip].
/// * Next med: `LogRepository.watchTodayData()` — the first due or
///   upcoming entry in `TodayData.dueDoses`, time only, never the name.
abstract final class ZebraHomeWidget {
  /// Must match the AppWidgetProvider class name on the Android side.
  static const String _androidProvider = 'ZebraWidget2x2Provider';

  /// Pushes the current streak / next-med values to the widget and asks
  /// Android to re-render it. Call after the store opens, and again
  /// after any log, med, or pantry change.
  static Future<void> publish(LogRepository repository) async {
    final meals = await repository.meals();
    final today = await repository.watchTodayData().first;

    String? nextMed;
    for (final dose in today.dueDoses) {
      if (dose.state == DoseState.due || dose.state == DoseState.upcoming) {
        nextMed = formatDoseTime(dose.scheduledAt);
        break;
      }
    }

    final data = ZebraWidgetData(
      streakDays: daysSinceLastSlip(
        meals.where((m) => !m.glutenFree).map((m) => m.timestamp),
        DateTime.now(),
      ),
      nextMedTime: nextMed,
    );
    for (final entry in data.toWidgetStorage().entries) {
      await HomeWidget.saveWidgetData<String>(
        entry.key,
        entry.value.toString(),
      );
    }
    await HomeWidget.updateWidget(name: _androidProvider);
  }

  /// Tile taps, already resolved. Emits nothing for taps that did not
  /// come from this widget.
  static Stream<ZebraWidgetTile> get taps =>
      HomeWidget.widgetClicked.map(ZebraWidgetTiles.fromTap).where(
            (tile) => tile != null,
          ).cast<ZebraWidgetTile>();

  /// The tile the app was cold-launched from, if any.
  static Future<ZebraWidgetTile?> launchTile() async =>
      ZebraWidgetTiles.fromTap(
        await HomeWidget.initiallyLaunchedFromHomeWidget(),
      );
}
