import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/allergy_profile.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../billing/entitlement.dart';
import '../billing/plus_page.dart';
import '../voice/voice_text_field.dart';
import '../care/backup_section.dart';
import '../packs/condition_pack.dart';
import 'privacy_page.dart';
import 'theme_picker.dart';
import 'watchlist_section.dart';

/// Profile: the user's condition pack and allergy watch list. Stored
/// only in the encrypted on-device store. The profile drives the
/// scanner's label verdicts and the meal-log heads-up; it is never
/// medical advice, and nothing here leaves the device.
class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    required this.repository,
    required this.themeId,
    required this.onThemeChanged,
    this.language = AppLanguage.english,
    this.onLanguageChanged,
  });

  final LogRepository repository;

  /// The active app theme and the way to change it (Settings).
  final AppThemeId themeId;
  final ValueChanged<AppThemeId> onThemeChanged;

  /// The active app language and the way to change it. Optional so
  /// the page can be pumped on its own; the shell always passes both.
  final AppLanguage language;
  final ValueChanged<AppLanguage>? onLanguageChanged;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  AllergyProfile? _profile;
  StreamSubscription<AllergyProfile>? _sub;
  StreamSubscription<String?>? _tierSub;
  StreamSubscription<String?>? _guidedSub;
  final TextEditingController _customController = TextEditingController();
  bool _saving = false;
  bool _guidedMode = false;
  Entitlement _entitlement = const Entitlement();

  @override
  void initState() {
    super.initState();
    _guidedSub = widget.repository.watchSetting('guided_mode').listen((v) {
      if (mounted) setState(() => _guidedMode = v == 'true');
    });
    _sub = widget.repository.watchProfile().listen((p) {
      if (mounted) setState(() => _profile = p);
    });
    _tierSub = widget.repository.watchSetting(kEntitlementTierKey).listen((tier) {
      if (mounted) {
        setState(() {
          _entitlement = Entitlement(tier: EntitlementTier.fromStorage(tier));
        });
      }
    });
  }

  Future<void> _openPlus() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PlusPage(repository: widget.repository),
      ),
    );
  }

  void _onPackTap(AllergyProfile profile, ConditionPack pack) {
    if (_saving || pack.id == profile.packId) return;
    if (!canUsePack(
      _entitlement,
      packId: pack.id,
      activePackId: profile.packId,
    )) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('That condition pack is part of Plus.'),
        ),
      );
      _openPlus();
      return;
    }
    _save(profile.copyWith(packId: pack.id));
  }

  @override
  void dispose() {
    _sub?.cancel();
    _tierSub?.cancel();
    _guidedSub?.cancel();
    _customController.dispose();
    super.dispose();
  }

  Future<void> _setGuidedMode(bool value) async {
    setState(() => _guidedMode = value);
    await widget.repository.setSetting(
      'guided_mode',
      value ? 'true' : 'false',
    );
  }

  Future<void> _save(AllergyProfile profile) async {
    setState(() {
      _profile = profile;
      _saving = true;
    });
    await widget.repository.saveProfile(profile);
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile saved on this device.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = _profile;
    if (profile == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Allergy profile')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Allergy profile')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          // Allergy profile summary (design): the active pack and
          // what the scanner is watching, from the real profile. The
          // detailed allergen switches stay below on this page.
          Card(
            child: ListTile(
              leading: const Icon(Icons.shield_outlined),
              title: const Text('Allergy profile'),
              subtitle: Text(
                '${packById(profile.packId).name} pack active. '
                'Watching: '
                '${profile.activeDefs.map((d) => d.label).join(', ')}'
                '${profile.customAllergens.isEmpty ? '' : ', plus ${profile.customAllergens.length} custom'}',
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          // Plus paywall card (design): terracotta, with the two
          // price pills from the product plan and Restore Purchases
          // under it. Gating is unchanged; the card opens the
          // existing Plus page, where buying and restoring live.
          Card(
            color: context.tokens.terracotta,
            child: InkWell(
              onTap: _openPlus,
              borderRadius:
                  BorderRadius.circular(context.tokens.cardRadius),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.workspace_premium_outlined,
                          color: Colors.white,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'Zebra Guardian Plus',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      _entitlement.isPlus
                          ? 'Plus active: ${_entitlement.label}. Thank you.'
                          : 'Every condition pack, plus FHIR, research '
                              'CSV and data quality reports. Logging, '
                              'scanning and the Doctor Report stay free.',
                      style: const TextStyle(color: Colors.white),
                    ),
                    if (!_entitlement.isPlus) ...[
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          _pricePill(context, '\$29.99 a year'),
                          const SizedBox(width: AppSpacing.sm),
                          _pricePill(context, '\$99 lifetime'),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          Center(
            child: TextButton(
              onPressed: _openPlus,
              child: const Text('Restore Purchases'),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Condition packs', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'The active pack sets the symptom and factor chips in the '
            'Log tab. Packs plug into the same tracker; your logs stay '
            'put when you switch.',
          ),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: Column(
              children: [
                for (final pack in allPacks)
                  ListTile(
                    leading: const Icon(Icons.shield_outlined),
                    title: Text(pack.name),
                    subtitle: Text(
                      '${pack.symptomOptions.length} symptoms, '
                      '${pack.factorOptions.length} factors preloaded.'
                      '${packRequiresPlus(pack.id) ? ' Plus.' : ''}',
                    ),
                    trailing: pack.id == profile.packId
                        ? Chip(
                            label: const Text('Active'),
                            backgroundColor: context.tokens.sage,
                            labelStyle: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                            side: BorderSide.none,
                          )
                        : packRequiresPlus(pack.id) && !_entitlement.isPlus
                            ? Chip(
                                label: const Text('Plus'),
                                backgroundColor: context.tokens.mustard,
                                labelStyle: TextStyle(
                                  color: context.tokens.ink,
                                  fontWeight: FontWeight.w600,
                                ),
                                side: BorderSide.none,
                              )
                            : null,
                    onTap: pack.id == profile.packId
                        ? null
                        : () => _onPackTap(profile, pack),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('App theme', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'The look of the whole app. Your choice is saved on this '
            'device and applies everywhere at once.',
          ),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  for (final dot in context.tokens.paletteDots.take(4))
                    Container(
                      width: 18,
                      height: 18,
                      margin: const EdgeInsets.only(right: AppSpacing.xs),
                      decoration: BoxDecoration(
                        color: dot,
                        shape: BoxShape.circle,
                        border: Border.all(color: context.tokens.outline),
                      ),
                    ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'Current: ${widget.themeId.displayName}',
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          ThemePicker(
            selected: widget.themeId,
            onChanged: widget.onThemeChanged,
          ),
          const SizedBox(height: AppSpacing.lg),
          // Language (bilingual plan, 2026-11-04): the whole app in
          // English or Spanish, switchable instantly, here and at
          // first open. Logged data never changes with the language.
          Text(
            context.strings.languageLabel,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(context.strings.languageBody),
          const SizedBox(height: AppSpacing.sm),
          SegmentedButton<AppLanguage>(
            segments: const [
              ButtonSegment(
                value: AppLanguage.english,
                label: Text('English'),
              ),
              ButtonSegment(
                value: AppLanguage.spanish,
                label: Text('Español'),
              ),
            ],
            selected: {widget.language},
            onSelectionChanged: (selection) =>
                widget.onLanguageChanged?.call(selection.first),
            style: SegmentedButton.styleFrom(
              minimumSize: const Size(0, 48),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          // Accessibility: guided mode lives here after onboarding,
          // next to the note about text size and screen readers.
          Text(
            context.strings.accessibilityLabel,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(context.strings.accessibilityBody),
          const SizedBox(height: AppSpacing.sm),
          SwitchListTile(
            title: Text(context.strings.guidedMode),
            subtitle: Text(context.strings.guidedModeBody),
            value: _guidedMode,
            onChanged: _setGuidedMode,
            contentPadding: EdgeInsets.zero,
          ),
          const SizedBox(height: AppSpacing.lg),
          Card(
            child: ListTile(
              leading: const Icon(Icons.description_outlined),
              title: const Text('Doctor Report'),
              subtitle: const Text(
                'Free, always. Build and share it from the Care tab.',
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: ListTile(
              leading: const Icon(Icons.backup_outlined),
              title: const Text('Encrypted backup and restore'),
              subtitle: const Text(
                'Password-protected export and restore live in the '
                'Care tab, under Backup and restore.',
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.sm,
              top: AppSpacing.xs,
            ),
            child: LastBackupLine(repository: widget.repository),
          ),
          const SizedBox(height: AppSpacing.md),
          // Privacy receipt (v17 change set 4): the network-activity
          // ledger, one tap from Profile.
          Card(
            child: ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: Text(context.strings.privacySectionTitle),
              subtitle: Text(context.strings.privacySectionBody),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => PrivacyPage(repository: widget.repository),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (packById(profile.packId).triggerCategories.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Histamine trigger watchlist',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Triggers people with MCAS commonly track. Turn on the '
              'ones you want to keep an eye on; watched triggers appear '
              'as one-tap factor chips in the Log tab. This list is '
              'general information only. It is not a finding about you, '
              'and it is not medical advice.',
            ),
            const SizedBox(height: AppSpacing.sm),
            WatchlistSection(
              repository: widget.repository,
              pack: packById(profile.packId),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Text('Watch these allergens', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'The scanner checks label data against this list, and the '
            'meal log gives you a heads-up when a food you type matches. '
            'Label information only: the package is the source of truth.',
          ),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: Column(
              children: [
                for (final def in allergenCatalog)
                  CheckboxListTile(
                    title: Text(def.label),
                    value: profile.allergenKeys.contains(def.key),
                    onChanged: _saving
                        ? null
                        : (checked) {
                            final keys = {...profile.allergenKeys};
                            if (checked ?? false) {
                              keys.add(def.key);
                            } else {
                              keys.remove(def.key);
                            }
                            _save(profile.copyWith(allergenKeys: keys));
                          },
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Custom entries', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final custom in profile.customAllergens)
                Chip(
                  label: Text(custom),
                  onDeleted: _saving
                      ? null
                      : () => _save(
                          profile.copyWith(
                            customAllergens: [
                              for (final c in profile.customAllergens)
                                if (c != custom) c,
                            ],
                          ),
                        ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: VoiceTextField(
                  controller: _customController,
                  labelText: 'Add an allergen or trigger',
                  hintText: 'e.g. malt, carrageenan',
                  onSubmitted: (_) => _addCustom(profile),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              FilledButton(
                onPressed: _saving ? null : () => _addCustom(profile),
                child: const Text('Add'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text(
            'Your profile is stored only in the encrypted store on this '
            'device. Barcode lookups send only the barcode digits.',
          ),
        ],
      ),
    );
  }

  Widget _pricePill(BuildContext context, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: context.tokens.terracotta,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _addCustom(AllergyProfile profile) {
    final value = _customController.text.trim();
    if (value.isEmpty) return;
    if (profile.customAllergens.any(
      (c) => c.toLowerCase() == value.toLowerCase(),
    )) {
      _customController.clear();
      return;
    }
    _customController.clear();
    _save(
      profile.copyWith(customAllergens: [...profile.customAllergens, value]),
    );
  }
}
