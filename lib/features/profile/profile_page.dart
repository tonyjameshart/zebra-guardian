import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/allergy_profile.dart';
import '../../theme.dart';
import '../packs/condition_pack.dart';

/// Profile: the user's condition pack and allergy watch list. Stored
/// only in the encrypted on-device store. The profile drives the
/// scanner's label verdicts and the meal-log heads-up; it is never
/// medical advice, and nothing here leaves the device.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  AllergyProfile? _profile;
  StreamSubscription<AllergyProfile>? _sub;
  final TextEditingController _customController = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _sub = widget.repository.watchProfile().listen((p) {
      if (mounted) setState(() => _profile = p);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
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
          Text('Condition pack', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: ListTile(
              leading: const Icon(Icons.shield_outlined),
              title: Text(celiacPack.name),
              subtitle: const Text(
                'Preloaded. More packs (POTS, MCAS, and others) plug into '
                'the same tracker as they ship.',
              ),
              trailing: const Chip(label: Text('Active')),
            ),
          ),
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
