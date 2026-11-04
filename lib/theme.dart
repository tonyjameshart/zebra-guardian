import 'package:flutter/material.dart';

/// Zebra Guardian's theme system.
///
/// Every screen consumes the ACTIVE theme only: colors, radii, border
/// weight, and the mascot style all come from [AppThemeTokens] and the
/// Material [ColorScheme] built here. Adding a theme is a data change
/// in this file, not a code change in screens. Screens must not
/// hard-code colors or radii that belong to a theme.
///
/// Three themes ship pre-installed:
/// * Cute and Soft (default): the minimal storybook look of the books.
///   Cream paper, sage, terracotta and mustard, thin dark-brown
///   outlines, rounded everything, gentle warmth.
/// * Retro Fantasy: the pixel quest look of the books' fantasy line.
///   Dungeon-dark surfaces, quest gold, parchment text, chunky borders.
/// * Clinical Clean: an original clean clinical look. White surfaces,
///   medical blue, crisp type, subtle shadows.
enum AppThemeId {
  cuteSoft('cute_soft', 'Cute and Soft',
      'Warm storybook paper, sage and terracotta, gentle and rounded.'),
  retroFantasy('retro_fantasy', 'Retro Fantasy',
      'Pixel quest windows, dungeon dark, quest gold and parchment.'),
  clinicalClean('clinical_clean', 'Clinical Clean',
      'Clean white surfaces, medical blue, crisp and calm.');

  const AppThemeId(this.storageKey, this.displayName, this.tagline);

  final String storageKey;
  final String displayName;
  final String tagline;

  static AppThemeId fromStorage(String? key) {
    for (final id in AppThemeId.values) {
      if (id.storageKey == key) return id;
    }
    return AppThemeId.cuteSoft;
  }
}

/// How the zebra mascot is drawn under a theme.
enum MascotStyle { soft, pixel, line }

/// Design tokens that vary by theme and are not covered by the
/// Material ColorScheme: paper and ink, outline color and weight,
/// corner radii, the caution accent, and the mascot style.
class AppThemeTokens extends ThemeExtension<AppThemeTokens> {
  const AppThemeTokens({
    required this.paper,
    required this.ink,
    required this.outline,
    required this.caution,
    required this.sage,
    required this.terracotta,
    required this.mustard,
    required this.cardRadius,
    required this.controlRadius,
    required this.borderWidth,
    required this.mascotStyle,
    required this.paletteDots,
  });

  /// The warm paper (or dungeon, or white) behind everything.
  final Color paper;

  /// Primary text and line color: dark brown, parchment, or slate.
  final Color ink;

  /// Border and outline color for cards and illustrations.
  final Color outline;

  /// The caution accent (label verdicts, expiry flags).
  final Color caution;

  /// The FigCraft design accents (v14 design pass): soft sage for
  /// calm/positive surfaces, terracotta for the scan call to action
  /// and "contains" verdicts, mustard for highlights, repeat actions
  /// and low-stock surfaces. Each theme maps them onto its own
  /// palette, so screens use the design language without hard-coding
  /// the Cute and Soft hex values.
  final Color sage;
  final Color terracotta;
  final Color mustard;

  final double cardRadius;
  final double controlRadius;

  /// Card border weight. Zero means borderless (shadows instead).
  final double borderWidth;

  final MascotStyle mascotStyle;

  /// The theme's signature colors, for picker previews.
  final List<Color> paletteDots;

  @override
  AppThemeTokens copyWith({
    Color? paper,
    Color? ink,
    Color? outline,
    Color? caution,
    Color? sage,
    Color? terracotta,
    Color? mustard,
    double? cardRadius,
    double? controlRadius,
    double? borderWidth,
    MascotStyle? mascotStyle,
    List<Color>? paletteDots,
  }) =>
      AppThemeTokens(
        paper: paper ?? this.paper,
        ink: ink ?? this.ink,
        outline: outline ?? this.outline,
        caution: caution ?? this.caution,
        sage: sage ?? this.sage,
        terracotta: terracotta ?? this.terracotta,
        mustard: mustard ?? this.mustard,
        cardRadius: cardRadius ?? this.cardRadius,
        controlRadius: controlRadius ?? this.controlRadius,
        borderWidth: borderWidth ?? this.borderWidth,
        mascotStyle: mascotStyle ?? this.mascotStyle,
        paletteDots: paletteDots ?? this.paletteDots,
      );

  @override
  AppThemeTokens lerp(AppThemeTokens? other, double t) {
    if (other == null) return this;
    return AppThemeTokens(
      paper: Color.lerp(paper, other.paper, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      caution: Color.lerp(caution, other.caution, t)!,
      sage: Color.lerp(sage, other.sage, t)!,
      terracotta: Color.lerp(terracotta, other.terracotta, t)!,
      mustard: Color.lerp(mustard, other.mustard, t)!,
      cardRadius: cardRadius + (other.cardRadius - cardRadius) * t,
      controlRadius: controlRadius + (other.controlRadius - controlRadius) * t,
      borderWidth: borderWidth + (other.borderWidth - borderWidth) * t,
      mascotStyle: t < 0.5 ? mascotStyle : other.mascotStyle,
      paletteDots: t < 0.5 ? paletteDots : other.paletteDots,
    );
  }
}

/// Convenience accessor: `context.tokens`.
extension ThemeTokensX on BuildContext {
  AppThemeTokens get tokens =>
      Theme.of(this).extension<AppThemeTokens>() ??
      AppTheme.tokensFor(AppThemeId.cuteSoft, Brightness.light);
}

class AppTheme {
  static const Color seed = Color(0xFF7A8B5A);

  /// Tokens for one theme and brightness, used for ThemeData building
  /// and for picker previews.
  static AppThemeTokens tokensFor(AppThemeId id, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    switch (id) {
      case AppThemeId.cuteSoft:
        return AppThemeTokens(
          paper: dark ? const Color(0xFF2E2620) : const Color(0xFFFFF6E8),
          ink: dark ? const Color(0xFFF3E6D3) : const Color(0xFF4A3428),
          outline: dark ? const Color(0xFF9A7B57) : const Color(0xFFA9805A),
          caution: dark ? const Color(0xFFE0A93E) : const Color(0xFFB07D10),
          sage: dark ? const Color(0xFF7E9B74) : const Color(0xFFA8C3A0),
          terracotta:
              dark ? const Color(0xFFD08A6E) : const Color(0xFFD97757),
          mustard: dark ? const Color(0xFFB08A34) : const Color(0xFFF2D38A),
          cardRadius: 24,
          controlRadius: 18,
          borderWidth: 1.5,
          mascotStyle: MascotStyle.soft,
          paletteDots: const [
            Color(0xFFFFF6E8),
            Color(0xFFA8C3A0),
            Color(0xFFD97757),
            Color(0xFFF2D38A),
            Color(0xFF4A3428),
          ],
        );
      case AppThemeId.retroFantasy:
        return AppThemeTokens(
          paper: dark ? const Color(0xFF17142B) : const Color(0xFFEFE0B8),
          ink: dark ? const Color(0xFFF2E3B3) : const Color(0xFF2A2118),
          outline: dark ? const Color(0xFFFFC93C) : const Color(0xFF7A5A20),
          caution: const Color(0xFFFF8A5C),
          sage: const Color(0xFF57C7A3),
          terracotta: const Color(0xFFC2512C),
          mustard: dark ? const Color(0xFFC9930A) : const Color(0xFFE3B505),
          cardRadius: 6,
          controlRadius: 4,
          borderWidth: 3,
          mascotStyle: MascotStyle.pixel,
          paletteDots: const [
            Color(0xFF17142B),
            Color(0xFFFFC93C),
            Color(0xFFEFE0B8),
            Color(0xFF57C7A3),
            Color(0xFFC2512C),
          ],
        );
      case AppThemeId.clinicalClean:
        return AppThemeTokens(
          paper: dark ? const Color(0xFF12181D) : const Color(0xFFFFFFFF),
          ink: dark ? const Color(0xFFE8EEF3) : const Color(0xFF17242E),
          outline: dark ? const Color(0xFF3A4750) : const Color(0xFFC9D4DE),
          caution: dark ? const Color(0xFFE0A93E) : const Color(0xFFB26A00),
          sage: dark ? const Color(0xFF5B84AE) : const Color(0xFF90CAF9),
          terracotta: const Color(0xFF1565C0),
          mustard: dark ? const Color(0xFF8A6414) : const Color(0xFFFFE082),
          cardRadius: 12,
          controlRadius: 10,
          borderWidth: 0,
          mascotStyle: MascotStyle.line,
          paletteDots: const [
            Color(0xFFFFFFFF),
            Color(0xFF1565C0),
            Color(0xFF90CAF9),
            Color(0xFFF2F5F8),
            Color(0xFF17242E),
          ],
        );
    }
  }

  static ColorScheme _schemeFor(AppThemeId id, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    switch (id) {
      case AppThemeId.cuteSoft:
        final base = ColorScheme.fromSeed(
          seedColor: seed,
          brightness: brightness,
        );
        return base.copyWith(
          surface: tokensFor(id, brightness).paper,
          surfaceContainerLow:
              dark ? const Color(0xFF3A2F26) : const Color(0xFFFFFDF6),
          surfaceContainer:
              dark ? const Color(0xFF443829) : const Color(0xFFF7EAD2),
          surfaceContainerLowest:
              dark ? const Color(0xFF241D17) : const Color(0xFFFFFDF6),
          onSurface: tokensFor(id, brightness).ink,
          outline: const Color(0xFFA9805A),
          outlineVariant:
              dark ? const Color(0xFF5C4A36) : const Color(0xFFD8C3A5),
          tertiary:
              dark ? const Color(0xFFD08A6E) : const Color(0xFFD97757),
          secondaryContainer:
              dark ? const Color(0xFF3A4A34) : const Color(0xFFD8E4D0),
          onSecondaryContainer: tokensFor(id, brightness).ink,
        );
      case AppThemeId.retroFantasy:
        final base = ColorScheme.fromSeed(
          seedColor: const Color(0xFFFFC93C),
          brightness: brightness,
        );
        return base.copyWith(
          primary: dark ? const Color(0xFFFFC93C) : const Color(0xFF8A6414),
          onPrimary: dark ? const Color(0xFF2A2118) : const Color(0xFFFFF6E8),
          secondary: const Color(0xFF57C7A3),
          tertiary: const Color(0xFFC2512C),
          surface: tokensFor(id, brightness).paper,
          surfaceContainerLow:
              dark ? const Color(0xFF221E3D) : const Color(0xFFF7ECD0),
          surfaceContainer:
              dark ? const Color(0xFF2B2650) : const Color(0xFFE4D096),
          surfaceContainerLowest:
              dark ? const Color(0xFF100D20) : const Color(0xFFFBF3D9),
          onSurface: tokensFor(id, brightness).ink,
          outline: tokensFor(id, brightness).outline,
          outlineVariant:
              dark ? const Color(0xFF4A4370) : const Color(0xFFB89B58),
        );
      case AppThemeId.clinicalClean:
        final base = ColorScheme.fromSeed(
          seedColor: const Color(0xFF1565C0),
          brightness: brightness,
        );
        return base.copyWith(
          surface: tokensFor(id, brightness).paper,
          surfaceContainerLow:
              dark ? const Color(0xFF1C242B) : const Color(0xFFF2F5F8),
          surfaceContainer:
              dark ? const Color(0xFF232D35) : const Color(0xFFE7EDF2),
          surfaceContainerLowest:
              dark ? const Color(0xFF0D1114) : const Color(0xFFFFFFFF),
          onSurface: tokensFor(id, brightness).ink,
          outlineVariant:
              dark ? const Color(0xFF2E3942) : const Color(0xFFDCE4EB),
        );
    }
  }

  /// The full ThemeData for one theme and brightness.
  static ThemeData data(AppThemeId id, Brightness brightness) {
    final tokens = tokensFor(id, brightness);
    final scheme = _schemeFor(id, brightness);
    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(tokens.cardRadius),
      side: tokens.borderWidth > 0
          ? BorderSide(color: tokens.outline, width: tokens.borderWidth)
          : BorderSide.none,
    );
    final retro = id == AppThemeId.retroFantasy;
    final clinical = id == AppThemeId.clinicalClean;
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      scaffoldBackgroundColor: tokens.paper,
      extensions: [tokens],
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.paper,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 22,
          fontWeight: retro ? FontWeight.w800 : FontWeight.w700,
          letterSpacing: retro ? 0.8 : -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: clinical ? 1 : 0,
        shadowColor: clinical ? const Color(0x22000000) : null,
        color: scheme.surfaceContainerLow,
        shape: cardShape,
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.controlRadius),
          ),
          textStyle: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: retro ? 0.5 : 0,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.controlRadius),
          ),
          side: tokens.borderWidth > 0
              ? BorderSide(color: tokens.outline, width: 1.5)
              : null,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            retro ? 4 : tokens.controlRadius - 4,
          ),
          side: tokens.borderWidth > 0
              ? BorderSide(color: tokens.outline, width: 1)
              : BorderSide.none,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.controlRadius - 4),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.controlRadius - 4),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.controlRadius - 4),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.secondaryContainer,
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: scheme.onSurface,
          ),
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.controlRadius - 6),
        ),
      ),
    );
  }

  /// Backwards-compatible defaults (Cute and Soft).
  static ThemeData light() => data(AppThemeId.cuteSoft, Brightness.light);
  static ThemeData dark() => data(AppThemeId.cuteSoft, Brightness.dark);
}

/// The spacing scale used across pages, so layouts breathe consistently.
class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}
