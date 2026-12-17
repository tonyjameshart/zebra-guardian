import 'package:flutter/material.dart';

import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../../theme/zebra_mascot.dart';
import '../help/help.dart';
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

/// First-run onboarding (v41 log-first): welcome, language first
/// (English / Español, big buttons), then the value in the chosen
/// language — log in seconds, pantry safety, Zara help, private
/// on this phone; no account and no paywall before a first log —
/// the theme choice (live preview), the condition pick (nothing
/// pre-selected), guided mode, Get Started, a Skip-for-now path
/// (finishes with no packs; the shell keeps stored defaults and
/// every choice stays changeable in Profile), and a Help Center
/// link. Identical layout/copy/flow/order on Android and iOS;
/// platform differences (permissions, widgets, health sources)
/// are labelled inside Help, not hidden in onboarding.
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
                    onTap: () => widget.onLanguageChanged(AppLanguage.english),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _languageButton(
                    context,
                    label: 'Español',
                    selected: widget.language == AppLanguage.spanish,
                    onTap: () => widget.onLanguageChanged(AppLanguage.spanish),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            // Log-first value, in the language just chosen:
            // what the first log gives you, before any setup
            // beyond this page. No account, no paywall first.
            Semantics(
              header: true,
              child: Text(
                _t(
                  'Log first. Setup can wait.',
                  'Registra primero. La configuración puede esperar.',
                ),
                style: theme.textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              _t(
                'No account is needed to start, and nothing asks '
                    'you to pay before your first log. The same '
                    'app, in the same order, on Android and iOS.',
                'No necesitas cuenta para empezar y nada te pide '
                    'pagar antes de tu primer registro. La misma '
                    'app, en el mismo orden, en Android e iOS.',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _valueCard(
              context,
              icon: Icons.edit_note,
              title: _t(
                'Log in seconds, by tap or voice',
                'Registra en segundos, por toque o voz',
              ),
              body: _t(
                'Symptoms, meals, medicines, pain, and how you '
                    'feel. Speak until Stop; the full transcript '
                    'is kept and reviewed before saving.',
                'Síntomas, comidas, medicamentos, dolor y cómo '
                    'te sientes. Habla hasta Detener; la '
                    'transcripción completa se conserva y se '
                    'revisa antes de guardar.',
              ),
            ),
            _valueCard(
              context,
              icon: Icons.qr_code_scanner,
              title: _t(
                'Check food safety by barcode',
                'Revisa la seguridad alimentaria por código',
              ),
              body: _t(
                'Scan a barcode and see ingredients checked '
                    'against your allergens, including gluten, '
                    'with the reason shown. Missing data is '
                    'labelled, never guessed safe.',
                'Escanea un código y mira los ingredientes '
                    'revisados contra tus alérgenos, incluido el '
                    'gluten, con el motivo visible. Los datos '
                    'faltantes se etiquetan, nunca se adivinan seguros.',
              ),
            ),
            _valueCard(
              context,
              icon: Icons.help_outline,
              title: _t(
                'Zara and Help know the page',
                'Zara y Ayuda conocen la página',
              ),
              body: _t(
                'After this screen, Zara\'s bubble floats on '
                    'the main pages with help for where you are. '
                    'The Help Center below covers every page, '
                    'card, and button, in English and Spanish.',
                'Tras esta pantalla, la burbuja de Zara flota '
                    'en las páginas principales con ayuda para '
                    'donde estás. El centro de ayuda de abajo '
                    'cubre cada página, tarjeta y botón, en '
                    'inglés y español.',
              ),
            ),
            _valueCard(
              context,
              icon: Icons.lock_outline,
              title: _t('Private on this phone', 'Privado en este teléfono'),
              body: _t(
                'Your log stays on the phone, encrypted. Edit, '
                    'delete, history, basic reports, and CSV '
                    'export are always yours.',
                'Tu registro queda en el teléfono, cifrado. '
                    'Editar, borrar, historial, informes básicos '
                    'y exportación CSV son siempre tuyos.',
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(s.pickALook, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            Text(s.pickALookBody),
            const SizedBox(height: AppSpacing.md),
            ThemePicker(
              selected: widget.themeId,
              onChanged: widget.onThemeChanged,
            ),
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
              style: FilledButton.styleFrom(minimumSize: const Size(0, 56)),
              child: Text(s.getStarted),
            ),
            const SizedBox(height: AppSpacing.sm),
            // Skip: explore/log first, choose packs later in
            // Profile. Empty packIds is the shell's documented
            // "keep stored defaults" path, so no main.dart
            // change is needed for skip to work.
            TextButton(
              onPressed: () => widget.onFinish(
                OnboardingResult(guidedMode: _guidedMode, packIds: const {}),
              ),
              style: TextButton.styleFrom(minimumSize: const Size(0, 56)),
              child: Text(
                _t(
                  'Skip for now — explore and log first',
                  'Saltar por ahora — explora y registra primero',
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => openHelpCenter(
                context,
                category: HelpCategory.gettingStarted,
              ),
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 56)),
              icon: const Icon(Icons.help_outline),
              label: Text(_t('Help & how it works', 'Ayuda y cómo funciona')),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(s.onboardingDisclaimer, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  /// Local bilingual strings for the v41 value/skip/help copy,
  /// following the v37/Zara pattern so app_language.dart needs
  /// no change for this feature.
  String _t(String en, String es) =>
      widget.language == AppLanguage.spanish ? es : en;

  Widget _valueCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String body,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 28),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(body),
                ],
              ),
            ),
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
            color: selected ? tokens.terracotta : scheme.surfaceContainerLowest,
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
