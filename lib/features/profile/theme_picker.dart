import 'package:flutter/material.dart';

import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../../theme/zebra_mascot.dart';

/// The theme picker: one preview card per pre-installed theme. Each
/// preview is built from that theme's own tokens (paper, ink, radius,
/// border, palette, mascot), so what you see is the theme itself, not
/// a picture of it. Used in onboarding and in Settings.
class ThemePicker extends StatelessWidget {
  const ThemePicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final AppThemeId selected;
  final ValueChanged<AppThemeId> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final id in AppThemeId.values) ...[
          _ThemePreviewCard(
            id: id,
            selected: id == selected,
            onTap: () => onChanged(id),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

class _ThemePreviewCard extends StatelessWidget {
  const _ThemePreviewCard({
    required this.id,
    required this.selected,
    required this.onTap,
  });

  final AppThemeId id;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final tokens = AppTheme.tokensFor(id, brightness);
    final lightTokens = AppTheme.tokensFor(id, Brightness.light);
    final darkTokens = AppTheme.tokensFor(id, Brightness.dark);
    final scheme = AppTheme.data(id, brightness).colorScheme;
    final s = context.strings;
    final spanish = s.isSpanish;
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              // Mini mock of the theme: paper, a card, palette dots.
              Container(
                width: 92,
                height: 72,
                decoration: BoxDecoration(
                  color: tokens.paper,
                  borderRadius: BorderRadius.circular(tokens.cardRadius / 2),
                  border: Border.all(
                    color: tokens.outline,
                    width: tokens.borderWidth > 0 ? tokens.borderWidth : 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ZebraMascot(
                      size: 40,
                      style: tokens.mascotStyle,
                      tokens: tokens,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (final dot in tokens.paletteDots.take(4))
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            decoration: BoxDecoration(
                              color: dot,
                              shape: BoxShape.circle,
                              border: Border.all(color: tokens.outline),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      id.localizedName(spanish),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(id.localizedTagline(spanish)),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Chip(
                          avatar: Icon(
                            Icons.light_mode,
                            size: 16,
                            color: lightTokens.ink,
                          ),
                          label: Text(spanish ? 'Claro' : 'Light'),
                          backgroundColor: lightTokens.paper,
                        ),
                        const SizedBox(width: 8),
                        Chip(
                          avatar: Icon(
                            Icons.dark_mode,
                            size: 16,
                            color: darkTokens.ink,
                          ),
                          label: Text(
                            spanish ? 'Oscuro' : 'Dark',
                            style: TextStyle(color: darkTokens.ink),
                          ),
                          backgroundColor: darkTokens.paper,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Icon(Icons.circle, size: 10, color: scheme.primary),
                        const SizedBox(width: 4),
                        // Expanded so the state line wraps inside
                        // the tile at 200 percent text instead of
                        // overflowing the row (2026-11-09).
                        Expanded(
                          child: Text(
                            selected ? s.themeInUse : s.themeTapToUse,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (selected)
                Icon(
                  Icons.check_circle,
                  color: Theme.of(context).colorScheme.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
