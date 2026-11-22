import 'package:home_widget/home_widget.dart';

import 'zebra_widget_data.dart';

/// Flutter side of the 2x2 home-screen widget.
///
/// Requires the `home_widget` package (integration step 1 in
/// ../README.md). Exposes tile taps as a stream of [ZebraWidgetTile]s
/// for the existing HomeShell navigation to consume, and the tile the
/// app was cold-launched from. Publishing the widget's values now
/// lives in ZebraWidgetSuite.
abstract final class ZebraHomeWidget {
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
