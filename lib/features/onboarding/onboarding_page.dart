import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../theme.dart';
import '../../theme/zebra_mascot.dart';
import '../profile/theme_picker.dart';

/// First-run onboarding: a short welcome, the theme choice (with a
/// live preview, since picking a theme restyles this very page), and a
/// get-started button. Skipping the theme choice keeps the default,
/// Cute and Soft. The choice can be changed later in Settings.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.repository,
    required this.themeId,
    required this.onThemeChanged,
    required this.onFinish,
  });

  final LogRepository repository;
  final AppThemeId themeId;
  final ValueChanged<AppThemeId> onThemeChanged;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            const SizedBox(height: AppSpacing.lg),
            const Center(child: ZebraMascot(size: 140)),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Welcome to Zebra Guardian',
              style: theme.textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'A calm place to log symptoms, meals, medications, and '
              'vitals, spot patterns on your own device, and bring your '
              'care team a clear report. Ten seconds a log is all it '
              'takes, and your data stays on this device.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            Text('Pick a look', style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'You can change this any time in Settings. The whole app '
              'restyles, including this page, so try them on.',
            ),
            const SizedBox(height: AppSpacing.md),
            ThemePicker(selected: themeId, onChanged: onThemeChanged),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: onFinish,
              child: const Text('Get started'),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Patterns the app finds are candidates for discussion '
              'with your care team, never a diagnosis.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
