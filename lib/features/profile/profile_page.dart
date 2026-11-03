import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/allergy_profile.dart';
import '../../theme.dart';
import '../billing/entitlement.dart';
import '../billing/plus_page.dart';
import '../packs/condition_pack.dart';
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
  });

  final LogRepository repository;

  /// The active app theme and the way to change it (Settings).
  final AppThemeId themeId;
  final ValueChanged<AppThemeId> onThemeChanged;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  AllergyProfile? _profile;
  StreamSubscription<AllergyProfile>? _sub;
  StreamSubscription<String?>? _tierSub;
  final TextEditingController _customController = TextEditingController();
  bool _saving = false;
  Entitlement _entitlement = const Entitlement();

  @override
  void initState() {
    super.initState();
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
    _customController.dispose();
    super.dispose();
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
          Text('Zebra Guardian Plus', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: ListTile(
              leading: const Icon(Icons.workspace_premium_outlined),
              title: Text(
                _entitlement.isPlus
                    ? 'Plus active: ${_entitlement.label}'
                    : 'Free plan',
              ),
              subtitle: const Text(
                'Plus unlocks every condition pack and the advanced '
                'evidence exports. Logging and the Doctor Report stay '
                'free.',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: _openPlus,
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
          ThemePicker(
            selected: widget.themeId,
            onChanged: widget.onThemeChanged,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Condition pack', style: theme.textTheme.titleMedium),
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
                        ? const Chip(label: Text('Active'))
                        : packRequiresPlus(pack.id) && !_entitlement.isPlus
                            ? const Icon(Icons.lock_outline)
                            : null,
                    onTap: pack.id == profile.packId
                        ? null
                        : () => _onPackTap(profile, pack),
                  ),
              ],
            ),
          ),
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
                child: TextField(
                  controller: _customController,
                  decoration: const InputDecoration(
                    labelText: 'Add an allergen or trigger',
                    hintText: 'e.g. malt, carrageenan',
                  ),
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
