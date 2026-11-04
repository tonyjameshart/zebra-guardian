import 'package:flutter/material.dart';

import '../../theme.dart';
import 'zebra_widget_data.dart';

/// In-app rendering of the 2x2 home-screen widget, using the active
/// theme's tokens. Two jobs:
///
/// 1. Design review: Tony can see the exact widget inside the app
///    before the native Android side is wired up.
/// 2. Tests: this is the layout the native `RemoteViews` version
///    (android/res/layout/zebra_widget_2x2.xml) must match.
///
/// Tapping a tile calls [onTileTap] with the same tile the home-screen
/// widget would deliver, so navigation can be tested end to end.
class ZebraWidget2x2Preview extends StatelessWidget {
  const ZebraWidget2x2Preview({
    super.key,
    required this.data,
    required this.onTileTap,
  });

  final ZebraWidgetData data;
  final ValueChanged<ZebraWidgetTile> onTileTap;

  static const _tileColors = <String, Color>{
    'scan': Color(0xFFF3C6AE), // terracotta tint
    'log': Color(0xFFCBD6B4), // sage tint
    'pantry': Color(0xFFF2D06B), // mustard tint
    'today': Color(0xFFFFFDF6), // cream card
  };

  static const _tileIcons = <String, IconData>{
    'scan': Icons.qr_code_scanner,
    'log': Icons.edit_note,
    'pantry': Icons.kitchen_outlined,
    'today': Icons.today,
  };

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final tiles = ZebraWidgetTiles.all;
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: tokens.paper,
          borderRadius: BorderRadius.circular(tokens.cardRadius + 4),
          border: Border.all(color: tokens.outline, width: tokens.borderWidth),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.shield_outlined, size: 20, color: tokens.ink),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Zebra Guardian',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: tokens.ink,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF7A8B5A),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    data.streakLabel,
                    style: const TextStyle(
                      color: Color(0xFFFFF6E8),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (final tile in tiles)
                    _tile(context, tile, tokens),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(
    BuildContext context,
    ZebraWidgetTile tile,
    AppThemeTokens tokens,
  ) {
    final subtitle =
        tile.id == 'today' ? data.todaySubtitle : tile.subtitle;
    return Material(
      color: _tileColors[tile.id],
      borderRadius: BorderRadius.circular(tokens.cardRadius - 2),
      child: InkWell(
        borderRadius: BorderRadius.circular(tokens.cardRadius - 2),
        onTap: () => onTileTap(tile),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(tokens.cardRadius - 2),
            border:
                Border.all(color: tokens.outline, width: tokens.borderWidth),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(_tileIcons[tile.id], size: 26, color: tokens.ink),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tile.label,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: tokens.ink,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5, color: tokens.ink),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
