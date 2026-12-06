import 'package:flutter/material.dart';

import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../../theme/zebra_mascot.dart';
import '../packs/condition_pack.dart';
import '../profile/theme_picker.dart';

/// What finishing onboarding reports: the guided-mode choice and
/// the condition packs the user picked (at least one — the page
/// never pre-selects, so a first run can no longer start life as
/// a celiac user by default). The first pick in [allPacks] display
/// order becomes the primary pack, the same rule Profile uses.
class OnboardingResult {
  const OnboardingResult({required this.guidedMode, required this.packIds});

  final bool guidedMode;

  /// The picked pack ids, in [allPacks] display order.
  final Set<String> packIds;
}

/// First-run onboarding: language first (English / Español, big
/// buttons, before anything else), a short welcome, the theme choice
/// (with a live preview, since picking a theme restyles this very
/// page), the condition pick (what the user tracks — nothing is
/// pre-selected), the guided-mode choice, and a get-started button.
///
/// Language and theme apply instantly on this page, so the user
/// confirms both in the language and look they will live with. The
/// guided-mode choice is reported to [onFinish] and stored by the
/// shell. Everything can be changed later in Profile.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({
    super.key,
    required this.themeId,
    required this.onThemeChanged,
    required this.language,
    required this.onLanguageChanged,
    required this.onFinish,
  });

  final AppThemeId themeId;
  final ValueChanged<AppThemeId> onThemeChanged;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;

  /// Finishing reports the guided-mode choice and the packs
  /// picked on the page.
  final ValueChanged<OnboardingResult> onFinish;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  bool _guidedMode = true;

  /// The packs picked on this page, in [allPacks] display order.
  /// Empty until the user picks at least one: nothing is
  /// pre-selected, and Get Started stays off until then.
  final Set<String> _pickedPackIds = {};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = context.strings;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            const SizedBox(height: AppSpacing.lg),
            const Center(child: ZebraMascot(size: 140)),
            const SizedBox(height: AppSpacing.md),
            Text(
              s.onboardingWelcome,
              style: theme.textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(s.onboardingBody, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.xl),
            Text(s.pickALanguage, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: _languageButton(
                    context,
                    label: 'English',
                    selected: widget.language == AppLanguage.english,
                    onTap: () =>
                        widget.onLanguageChanged(AppLanguage.english),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _languageButton(
                    context,
                    label: 'Español',
                    selected: widget.language == AppLanguage.spanish,
                    onTap: () =>
                        widget.onLanguageChanged(AppLanguage.spanish),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(s.pickALook, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            Text(s.pickALookBody),
            const SizedBox(height: AppSpacing.md),
            ThemePicker(selected: widget.themeId, onChanged: widget.onThemeChanged),
            const SizedBox(height: AppSpacing.xl),
            // What the user tracks (UI assessment, 2026-12-06):
            // onboarding never asked, so every new user started
            // as a celiac user. Multi-select chips for all ten
            // packs, none pre-selected; Get Started stays off
            // until at least one is picked.
            Text(s.onboardingPickPacks, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            Text(s.onboardingPickPacksBody),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final pack in allPacks)
                  FilterChip(
                    label: Text(pack.name),
                    selected: _pickedPackIds.contains(pack.id),
                    onSelected: (selected) => setState(() {
                      if (selected) {
                        _pickedPackIds.add(pack.id);
                      } else {
                        _pickedPackIds.remove(pack.id);
                      }
                    }),
                  ),
              ],
            ),
            if (_pickedPackIds.isEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                s.onboardingPickAtLeastOne,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            SwitchListTile(
              title: Text(s.guidedMode),
              subtitle: Text(s.guidedModeBody),
              value: _guidedMode,
              onChanged: (value) => setState(() => _guidedMode = value),
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: _pickedPackIds.isEmpty
                  ? null
                  : () => widget.onFinish(
                      OnboardingResult(
                        guidedMode: _guidedMode,
                        packIds: {
                          for (final pack in allPacks)
                            if (_pickedPackIds.contains(pack.id)) pack.id,
                        },
                      ),
                    ),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 56),
              ),
              child: Text(s.getStarted),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(s.onboardingDisclaimer, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  /// A language choice big enough to tap with any thumb, with the
  /// selected state in words and a check, not color alone.
  Widget _languageButton(
    BuildContext context, {
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.cardRadius),
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: selected
                ? tokens.terracotta
                : scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(tokens.cardRadius),
            border: Border.all(
              color: selected ? tokens.terracotta : tokens.outline,
              width: tokens.borderWidth > 0 ? tokens.borderWidth : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (selected) ...[
                Icon(Icons.check, size: 20, color: tokens.onTerracotta),
                const SizedBox(width: AppSpacing.xs),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: selected ? tokens.onTerracotta : scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
