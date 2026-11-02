import 'package:flutter/material.dart';

import '../theme.dart';

/// The Zebra Guardian mascot: an original zebra of our own for the
/// zebra community. It is not copied from any book or show character.
///
/// Two themes show bundled artwork wherever the mascot appears
/// (Today welcome card, onboarding and theme previews, splash, and
/// the Pantry empty state):
///
/// * Cute and Soft: the storybook zebra artwork
///   (assets/mascot/zebra_mascot.png), front-facing with a big head
///   carried high on a long striped neck, standing in a sage meadow.
/// * Retro Fantasy: the armored pixel-knight zebra artwork
///   (assets/mascot/zebra_knight.png) against its dungeon wall.
///
/// Clinical Clean shows no mascot at all, by design: under that
/// theme this widget collapses to nothing, so cards and empty
/// states simply begin with their text.
class ZebraMascot extends StatelessWidget {
  const ZebraMascot({super.key, this.size = 96, this.style, this.tokens});

  final double size;
  final MascotStyle? style;
  final AppThemeTokens? tokens;

  /// Bundled storybook artwork shown for [MascotStyle.soft].
  static const String softAsset = 'assets/mascot/zebra_mascot.png';

  /// Bundled pixel-knight artwork shown for [MascotStyle.pixel].
  static const String knightAsset = 'assets/mascot/zebra_knight.png';

  /// The storybook artwork's own cream background, sampled from the
  /// image, so the margins around it inside the box are invisible.
  static const Color _softArtPaper = Color(0xFFFDF5E6);

  /// The knight artwork's dungeon-indigo background, sampled from
  /// the image's corners, so its margins blend the same way.
  static const Color _knightArtPaper = Color(0xFF131129);

  @override
  Widget build(BuildContext context) {
    final activeTokens = tokens ?? context.tokens;
    switch (style ?? activeTokens.mascotStyle) {
      case MascotStyle.soft:
        return _artwork(activeTokens, softAsset, _softArtPaper);
      case MascotStyle.pixel:
        return _artwork(activeTokens, knightAsset, _knightArtPaper);
      case MascotStyle.line:
        // Clinical Clean carries no mascot.
        return const SizedBox.shrink();
    }
  }

  Widget _artwork(AppThemeTokens tokens, String asset, Color paper) {
    return SizedBox(
      width: size,
      height: size * 1.12,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(tokens.cardRadius / 2),
        child: ColoredBox(
          color: paper,
          child: Image(image: AssetImage(asset), fit: BoxFit.contain),
        ),
      ),
    );
  }
}
