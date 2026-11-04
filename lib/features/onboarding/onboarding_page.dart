import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../../theme/zebra_mascot.dart';
import '../profile/theme_picker.dart';

/// First-run onboarding: language first (English / Español, big
/// buttons, before anything else), a short welcome, the theme choice
/// (with a live preview, since picking a theme restyles this very
/// page), the guided-mode choice, and a get-started button.
///
/// Language and theme apply instantly on this page, so the user
/// confirms both in the language and look they will live with. The
/// guided-mode choice is reported to [onFinish] and stored by the
/// shell. Everything can be changed later in Profile.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({
    super.key,
    required this.repository,
    required this.themeId,
    required this.onThemeChanged,
    required this.language,
    required this.onLanguageChanged,
    required this.onFinish,
  });

  final LogRepository repository;
  final AppThemeId themeId;
  final ValueChanged<AppThemeId> onThemeChanged;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;

  /// Finishing reports whether guided mode should start on.
  final ValueChanged<bool> onFinish;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  bool _guidedMode = true;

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
            SwitchListTile(
              title: Text(s.guidedMode),
              subtitle: Text(s.guidedModeBody),
              value: _guidedMode,
              onChanged: (value) => setState(() => _guidedMode = value),
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: () => widget.onFinish(_guidedMode),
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
                const Icon(Icons.check, size: 20, color: Colors.white),
                const SizedBox(width: AppSpacing.xs),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
