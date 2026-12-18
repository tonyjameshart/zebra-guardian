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
/// * Cute Zara (default, storage key cute_soft): the minimal storybook look of the books.
///   Cream paper, sage, terracotta and mustard, thin dark-brown
///   outlines, rounded everything, gentle warmth.
/// * Retro Fantasy: the pixel quest look of the books' fantasy line.
///   Dungeon-dark surfaces, quest gold, parchment text, chunky borders.
/// * Clinical Clean: an original clean clinical look. White surfaces,
///   medical blue, crisp type, subtle shadows.
enum AppThemeId {
  lightMeadow(
    'light_meadow',
    'Light Meadow',
    'Fresh-install default: pale meadow green, cream, sage and warm sun.',
    'Pradera clara',
    'Verde pradera pÃ¡lido, crema, salvia y sol cÃ¡lido.',
  ),
  cuteSoft(
    'cute_soft',
    'Cute Zara',
    'Cute Zara in light and dark: soft lavender by day, deep plum by night, rounded and gentle.',
    'Zara tierna',
    'Lavanda suave, tÃ­tulos morados, redondeado y amable.',
  ),
  retroFantasy(
    'retro_fantasy',
    'Retro Fantasy',
    'Pixel quest windows, dungeon dark, quest gold and parchment.',
    'FantasÃ­a retro',
    'Ventanas de misiÃ³n pixelada, mazmorra oscura, oro de misiÃ³n y pergamino.',
  ),
  clinicalClean(
    'clinical_clean',
    'Clinical Clean',
    'Clean white surfaces, medical blue, crisp and calm.',
    'ClÃ­nico y limpio',
    'Superficies blancas y limpias, azul mÃ©dico, claro y tranquilo.',
  );

  const AppThemeId(
    this.storageKey,
    this.displayName,
    this.tagline,
    this.displayNameEs,
    this.taglineEs,
  );

  final String storageKey;
  final String displayName;
  final String tagline;

  /// Spanish display name and tagline, used when the app language
  /// is Spanish (theme names are part of the visible UI, so they
  /// follow the app language like everything else).
  final String displayNameEs;
  final String taglineEs;

  String localizedName(bool spanish) => spanish ? displayNameEs : displayName;

  String localizedTagline(bool spanish) => spanish ? taglineEs : tagline;

  static AppThemeId fromStorage(String? key) {
    for (final id in AppThemeId.values) {
      if (id.storageKey == key) return id;
    }
    return AppThemeId.lightMeadow;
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
    required this.severitySelected,
    required this.onSeveritySelected,
    required this.onSage,
    required this.onTerracotta,
    required this.accentText,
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

  /// The fill for a SELECTED severity chip, and the text on it.
  /// The website demo (zebraguardian.app) commits severity to a
  /// deep mustard with ink text while every other chip selects in
  /// sage; severity pickers wrap their chips in a ChipTheme built
  /// from these two tokens (see severityChipScope in log_shared).
  final Color severitySelected;
  final Color onSeveritySelected;

  /// Text and icon color to place ON a [sage] surface. Ink in the
  /// light themes, white in the dark themes: each pairing clears
  /// WCAG AA 4.5:1 for normal text against its sage (accessibility
  /// pass 2026-11-09; the ratios are pinned by
  /// test/theme_contrast_test.dart). Never put white on a light
  /// sage or ink on a dark sage; both fail badly.
  final Color onSage;

  /// Text and icon color to place ON a [terracotta] surface.
  /// White in every theme and brightness; the terracotta values
  /// themselves were darkened where white fell short of 4.5:1.
  final Color onTerracotta;

  /// The terracotta accent adjusted for use AS text on the
  /// lightest surface (bottom navigation selected label, price
  /// pills). In the dark themes the terracotta token itself is
  /// darkened for white text on top of it, which would sink the
  /// same hue as text on a dark surface, so the text variant
  /// lightens instead. Clears 4.5:1 on surfaceContainerLowest in
  /// all six theme and brightness combinations.
  final Color accentText;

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
    Color? severitySelected,
    Color? onSeveritySelected,
    Color? onSage,
    Color? onTerracotta,
    Color? accentText,
    double? cardRadius,
    double? controlRadius,
    double? borderWidth,
    MascotStyle? mascotStyle,
    List<Color>? paletteDots,
  }) => AppThemeTokens(
    paper: paper ?? this.paper,
    ink: ink ?? this.ink,
    outline: outline ?? this.outline,
    caution: caution ?? this.caution,
    sage: sage ?? this.sage,
    terracotta: terracotta ?? this.terracotta,
    mustard: mustard ?? this.mustard,
    severitySelected: severitySelected ?? this.severitySelected,
    onSeveritySelected: onSeveritySelected ?? this.onSeveritySelected,
    onSage: onSage ?? this.onSage,
    onTerracotta: onTerracotta ?? this.onTerracotta,
    accentText: accentText ?? this.accentText,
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
      severitySelected: Color.lerp(
        severitySelected,
        other.severitySelected,
        t,
      )!,
      onSeveritySelected: Color.lerp(
        onSeveritySelected,
        other.onSeveritySelected,
        t,
      )!,
      onSage: Color.lerp(onSage, other.onSage, t)!,
      onTerracotta: Color.lerp(onTerracotta, other.onTerracotta, t)!,
      accentText: Color.lerp(accentText, other.accentText, t)!,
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
      AppTheme.tokensFor(AppThemeId.lightMeadow, Brightness.light);
}

class AppTheme {
  static const Color seed = Color(0xFF7A8B5A);

  /// Tokens for one theme and brightness, used for ThemeData building
  /// and for picker previews.
  static AppThemeTokens tokensFor(AppThemeId id, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    switch (id) {
      case AppThemeId.lightMeadow:
        return AppThemeTokens(
          paper: dark ? const Color(0xFF16241A) : const Color(0xFFF7FBEF),
          ink: dark ? const Color(0xFFEAF5E4) : const Color(0xFF22331F),
          outline: dark ? const Color(0xFF5F7D5A) : const Color(0xFFB9D2A8),
          caution: dark ? const Color(0xFFFBBF24) : const Color(0xFF7C2D12),
          sage: dark ? const Color(0xFF2E5A44) : const Color(0xFFDDEBCB),
          terracotta: dark ? const Color(0xFFE8874A) : const Color(0xFFA84A28),
          mustard: dark ? const Color(0xFF8A6414) : const Color(0xFFFFE9A8),
          severitySelected: dark
              ? const Color(0xFFFFE9A8)
              : const Color(0xFF1D4ED8),
          onSeveritySelected: dark ? const Color(0xFF22331F) : Colors.white,
          onSage: dark ? Colors.white : const Color(0xFF22331F),
          onTerracotta: dark ? const Color(0xFF22331F) : Colors.white,
          accentText: dark ? const Color(0xFFB9D2A8) : const Color(0xFF3E6B3A),
          cardRadius: 20,
          controlRadius: 14,
          borderWidth: 1,
          mascotStyle: MascotStyle.soft,
          paletteDots: const [
            Color(0xFFF7FBEF),
            Color(0xFFDDEBCB),
            Color(0xFF7A8B5A),
            Color(0xFFFFE9A8),
            Color(0xFF22331F),
          ],
        );
      case AppThemeId.cuteSoft:
        // Gaila design adapted (Tony, 2026-12-09: her mockups
        // as inspiration, adapted to the current version).
        // Soft lavender paper, deep purple ink, lavender tiles,
        // peach accent, very rounded. Contrast pairings clear
        // WCAG AA 4.5:1 (pinned by theme_contrast_test).
        return AppThemeTokens(
          paper: dark ? const Color(0xFF241245) : const Color(0xFFF3EFFF),
          ink: dark ? const Color(0xFFF5F0FF) : const Color(0xFF2E1065),
          outline: dark ? const Color(0xFF8B7BC7) : const Color(0xFFB7A6E8),
          caution: dark ? const Color(0xFFFBBF24) : const Color(0xFF92400E),
          // Lavender tile surface (was sage): ink text in light,
          // white on the deeper dark lavender.
          sage: dark ? const Color(0xFF4C1D95) : const Color(0xFFDDD0FA),
          // Purple primary accent (was terracotta).
          terracotta: dark ? const Color(0xFF7C3AED) : const Color(0xFF6D28D9),
          // Peach/amber highlight (was mustard).
          mustard: dark ? const Color(0xFF92400E) : const Color(0xFFFDE8D7),
          // Selected severity: Gaila's dark-purple chip, light text.
          severitySelected: dark
              ? const Color(0xFF5EEAD4)
              : const Color(0xFF0F766E),
          onSeveritySelected: dark ? const Color(0xFF134E4A) : Colors.white,
          onSage: dark ? Colors.white : const Color(0xFF2E1065),
          onTerracotta: Colors.white,
          accentText: dark ? const Color(0xFFC4B5FD) : const Color(0xFF5B21B6),
          cardRadius: 24,
          controlRadius: 16,
          borderWidth: 1,
          mascotStyle: MascotStyle.soft,
          paletteDots: const [
            Color(0xFFF3EFFF),
            Color(0xFFDDD0FA),
            Color(0xFF6D28D9),
            Color(0xFFFDE8D7),
            Color(0xFF2E1065),
          ],
        );
      case AppThemeId.retroFantasy:
        return AppThemeTokens(
          paper: dark ? const Color(0xFF17142B) : const Color(0xFFEFE0B8),
          ink: dark ? const Color(0xFFF2E3B3) : const Color(0xFF2A2118),
          outline: dark ? const Color(0xFFFFC93C) : const Color(0xFF7A5A20),
          // Caution split by brightness (2026-11-09): the shared
          // bright orange read at 1.98 as text on the light card;
          // the light value is a deep rust that clears 4.5:1, the
          // dark value is unchanged (6.84).
          caution: dark ? const Color(0xFFFF8A5C) : const Color(0xFF9C3F1B),
          // Sage split by brightness: the shared teal keeps ink
          // text in light (7.60); the dark value is deepened so
          // white text on it clears 4.5:1 (ink on the teal was
          // 1.62, white was 2.08).
          sage: dark ? const Color(0xFF2E7D64) : const Color(0xFF57C7A3),
          terracotta: const Color(0xFFC2512C),
          // Dark mustard darkened so the parchment ink on it
          // clears 4.5:1 (was 2.14).
          mustard: dark ? const Color(0xFF755506) : const Color(0xFFE3B505),
          severitySelected: const Color(0xFF1D4ED8),
          onSeveritySelected: Colors.white,
          onSage: dark ? Colors.white : const Color(0xFF2A2118),
          onTerracotta: Colors.white,
          accentText: dark ? const Color(0xFFD96C47) : const Color(0xFF9C3F1B),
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
          // Caution darkened in light (2026-11-09): as text on
          // card and paper it was 3.87 and 4.24, under 4.5.
          caution: dark ? const Color(0xFFE0A93E) : const Color(0xFF8E5500),
          // Dark sage (the clinical blue) darkened so white text
          // on it clears 4.5:1 (was 3.92); light keeps ink (9.04).
          sage: dark ? const Color(0xFF4B6C8F) : const Color(0xFF90CAF9),
          terracotta: const Color(0xFF1565C0),
          mustard: dark ? const Color(0xFF8A6414) : const Color(0xFFFFE082),
          severitySelected: dark
              ? const Color(0xFFC4B5FD)
              : const Color(0xFF6D28D9),
          onSeveritySelected: dark ? const Color(0xFF2E1065) : Colors.white,
          onSage: dark ? Colors.white : const Color(0xFF17242E),
          onTerracotta: Colors.white,
          accentText: dark ? const Color(0xFF79AEE0) : const Color(0xFF1565C0),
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
      case AppThemeId.lightMeadow:
        final base = ColorScheme.fromSeed(
          seedColor: const Color(0xFF7A8B5A),
          brightness: brightness,
        );
        return base.copyWith(
          primary: dark ? const Color(0xFFB9D2A8) : const Color(0xFF4A6B2F),
          onPrimary: dark ? const Color(0xFF22331F) : Colors.white,
          surface: tokensFor(id, brightness).paper,
          surfaceContainerLow: dark
              ? const Color(0xFF1E3122)
              : const Color(0xFFFFFFFF),
          surfaceContainer: dark
              ? const Color(0xFF2A442E)
              : const Color(0xFFE6F0D8),
          surfaceContainerLowest: dark
              ? const Color(0xFF101B12)
              : const Color(0xFFFCFEF7),
          onSurface: tokensFor(id, brightness).ink,
          outline: tokensFor(id, brightness).outline,
          outlineVariant: dark
              ? const Color(0xFF3E5A3A)
              : const Color(0xFFCFE0BC),
          secondaryContainer: dark
              ? const Color(0xFFB9D2A8)
              : const Color(0xFF4A6B2F),
          onSecondaryContainer: dark ? const Color(0xFF22331F) : Colors.white,
        );
      case AppThemeId.cuteSoft:
        final base = ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C3AED),
          brightness: brightness,
        );
        return base.copyWith(
          primary: dark ? const Color(0xFFC4B5FD) : const Color(0xFF6D28D9),
          onPrimary: dark ? const Color(0xFF241245) : Colors.white,
          surface: tokensFor(id, brightness).paper,
          surfaceContainerLow: dark
              ? const Color(0xFF2E1A57)
              : const Color(0xFFFFFFFF),
          surfaceContainer: dark
              ? const Color(0xFF3B1470)
              : const Color(0xFFE9E2FD),
          surfaceContainerLowest: dark
              ? const Color(0xFF1B0B38)
              : const Color(0xFFFBFAFF),
          onSurface: tokensFor(id, brightness).ink,
          outline: dark ? const Color(0xFF8B7BC7) : const Color(0xFFB7A6E8),
          outlineVariant: dark
              ? const Color(0xFF4C3575)
              : const Color(0xFFD9CFF7),
          tertiary: dark ? const Color(0xFFFDBA74) : const Color(0xFFB45309),
          // Selected chip/nav pill: deep purple, white text
          // (Gaila's selected-state treatment).
          secondaryContainer: dark
              ? const Color(0xFFC4B5FD)
              : const Color(0xFF5B21B6),
          onSecondaryContainer: dark ? const Color(0xFF241245) : Colors.white,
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
          // v48 actual-widget contrast: seed onSecondary was
          // 2.08 on the teal in light; ink clears AA. Tertiary
          // rust takes white (4.66) in both brightnesses.
          onSecondary: const Color(0xFF2A2118),
          tertiary: const Color(0xFFC2512C),
          onTertiary: Colors.white,
          surface: tokensFor(id, brightness).paper,
          surfaceContainerLow: dark
              ? const Color(0xFF221E3D)
              : const Color(0xFFF7ECD0),
          surfaceContainer: dark
              ? const Color(0xFF2B2650)
              : const Color(0xFFE4D096),
          surfaceContainerLowest: dark
              ? const Color(0xFF100D20)
              : const Color(0xFFFBF3D9),
          onSurface: tokensFor(id, brightness).ink,
          outline: tokensFor(id, brightness).outline,
          outlineVariant: dark
              ? const Color(0xFF4A4370)
              : const Color(0xFFB89B58),
        );
      case AppThemeId.clinicalClean:
        final base = ColorScheme.fromSeed(
          seedColor: const Color(0xFF1565C0),
          brightness: brightness,
        );
        return base.copyWith(
          surface: tokensFor(id, brightness).paper,
          surfaceContainerLow: dark
              ? const Color(0xFF1C242B)
              : const Color(0xFFF2F5F8),
          surfaceContainer: dark
              ? const Color(0xFF232D35)
              : const Color(0xFFE7EDF2),
          surfaceContainerLowest: dark
              ? const Color(0xFF0D1114)
              : const Color(0xFFFFFFFF),
          onSurface: tokensFor(id, brightness).ink,
          outlineVariant: dark
              ? const Color(0xFF2E3942)
              : const Color(0xFFDCE4EB),
        );
    }
  }

  /// The full ThemeData for one theme and brightness.
  static ThemeData data(AppThemeId id, Brightness brightness) {
    final tokens = tokensFor(id, brightness);
    final scheme = _schemeFor(id, brightness);
    // Bundled fonts (2026-12-06, Tonyâ€™s pick): Baloo 2 for display
    // and headings, Nunito for body and labels â€” the booksâ€™
    // storybook look. Derived from the same Material 2021 text
    // theme ThemeData would use, so sizes, weights, and colors
    // are untouched; only the family changes. All three themes
    // and both brightnesses pick this up through data().
    // The Material 2021 base hardcodes Roboto on every style;
    // apply Nunito across the whole base first, so no slot
    // keeps Roboto, then Baloo 2 takes the display slots below.
    final baseText =
        (brightness == Brightness.dark
                ? Typography.material2021(colorScheme: scheme).white
                : Typography.material2021(colorScheme: scheme).black)
            .apply(fontFamily: 'Nunito');
    final textTheme = baseText.copyWith(
      displayLarge: baseText.displayLarge?.copyWith(fontFamily: 'Baloo2'),
      displayMedium: baseText.displayMedium?.copyWith(fontFamily: 'Baloo2'),
      displaySmall: baseText.displaySmall?.copyWith(fontFamily: 'Baloo2'),
      headlineLarge: baseText.headlineLarge?.copyWith(fontFamily: 'Baloo2'),
      headlineMedium: baseText.headlineMedium?.copyWith(fontFamily: 'Baloo2'),
      headlineSmall: baseText.headlineSmall?.copyWith(fontFamily: 'Baloo2'),
      titleLarge: baseText.titleLarge?.copyWith(fontFamily: 'Baloo2'),
    );
    // Cute and Soft cards carry the website demo's soft border
    // (a low-strength brown, ~18% â€” outlineVariant at 1px), not
    // the full-strength outline the illustrations and chips use.
    final cardSide = tokens.borderWidth > 0
        ? BorderSide(
            color: id == AppThemeId.cuteSoft
                ? scheme.outlineVariant
                : tokens.outline,
            width: id == AppThemeId.cuteSoft ? 1 : tokens.borderWidth,
          )
        : BorderSide.none;
    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(tokens.cardRadius),
      side: cardSide,
    );
    final retro = id == AppThemeId.retroFantasy;
    final clinical = id == AppThemeId.clinicalClean;
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      fontFamily: 'Nunito',
      textTheme: textTheme,
      scaffoldBackgroundColor: tokens.paper,
      extensions: [tokens],
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.paper,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        // The demo centers its screen titles; Cute and Soft
        // follows it. The other themes keep their own alignment.
        centerTitle: id == AppThemeId.cuteSoft,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontFamily: 'Baloo2',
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
          minimumSize: const Size(48, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.controlRadius),
          ),
          textStyle: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            letterSpacing: retro ? 0.5 : 0,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.controlRadius),
          ),
          side: tokens.borderWidth > 0
              ? BorderSide(color: tokens.outline, width: 1.5)
              : null,
        ),
      ),
      chipTheme: ChipThemeData(
        // Pill chips, as in the website demo (Retro keeps its
        // squared quest corners). Selected chips take the
        // scheme's secondaryContainer pair â€” for Cute and Soft
        // that is the demo's deep sage with cream text, pinned
        // here through secondaryLabelStyle.
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(retro ? 4 : 999),
          side: tokens.borderWidth > 0
              ? BorderSide(color: tokens.outline, width: 1)
              : BorderSide.none,
        ),
        labelStyle: TextStyle(color: scheme.onSurface),
        secondaryLabelStyle: TextStyle(
          color: scheme.onSecondaryContainer,
          fontWeight: FontWeight.w600,
        ),
        checkmarkColor: scheme.onSecondaryContainer,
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
        backgroundColor: scheme.surfaceContainerLow,
        // Fresh design pass (2026-12-09): a filled sage pill
        // behind the selected destination, so the current tab
        // reads at a glance. Unselected labels and icons sit
        // back at 65% ink.
        indicatorColor: scheme.secondaryContainer,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? scheme.onSecondaryContainer
                : scheme.onSurface.withValues(alpha: 0.65),
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            color: selected
                ? tokens.accentText
                : scheme.onSurface.withValues(alpha: 0.65),
          );
        }),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.cardRadius),
        ),
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.cardRadius),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.controlRadius - 6),
        ),
      ),
    );
  }

  /// Backwards-compatible defaults (Cute and Soft).
  static ThemeData light() => data(AppThemeId.lightMeadow, Brightness.light);
  static ThemeData dark() => data(AppThemeId.lightMeadow, Brightness.dark);
}

/// The spacing scale used across pages, so layouts breathe consistently.
class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

/// Bottom padding for a page-level scroll view: the base spacing plus
/// the system navigation bar's inset, so the last item can always
/// scroll fully clear of the bar. The app draws edge-to-edge; on
/// phones with a 3-button nav bar the plain bottom padding leaves the
/// final action half-hidden behind the bar (field report 2026-11-07:
/// "Scan another" on the scan verdict). Reads viewPadding, which
/// always reflects the raw system inset even when an ancestor has
/// consumed MediaQuery.padding.
double pageBottomInset(BuildContext context, double base) =>
    base + MediaQuery.viewPaddingOf(context).bottom;

/// v42: selectable appearance for every theme, notably Cute Zara
/// light/dark. System follows Android/iOS; Light/Dark pin it.
/// Identical control, labels, and storage on both platforms.
enum AppThemeModePreference {
  system('system'),
  light('light'),
  dark('dark');

  const AppThemeModePreference(this.storageKey);
  final String storageKey;
  ThemeMode get themeMode => switch (this) {
    AppThemeModePreference.system => ThemeMode.system,
    AppThemeModePreference.light => ThemeMode.light,
    AppThemeModePreference.dark => ThemeMode.dark,
  };
  String label(bool spanish) => switch (this) {
    AppThemeModePreference.system => spanish ? 'Sistema' : 'System',
    AppThemeModePreference.light => spanish ? 'Claro' : 'Light',
    AppThemeModePreference.dark => spanish ? 'Oscuro' : 'Dark',
  };
  static AppThemeModePreference fromStorage(String? key) {
    for (final v in values) {
      if (v.storageKey == key) return v;
    }
    return AppThemeModePreference.system;
  }
}
