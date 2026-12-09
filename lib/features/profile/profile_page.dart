import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/allergy_profile.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../billing/entitlement.dart';
import '../billing/plus_page.dart';
import '../care/backup_section.dart';
import '../demo/pack_demo_data.dart';
import '../import/universal_import_page.dart';
import '../packs/condition_pack.dart';
import '../voice/voice_text_field.dart';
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
    this.settingsRepository,
    this.demoDataActive = false,
  });

  final LogRepository repository;

  /// The real store's repository, passed when [repository] is
  /// the sandboxed demo-data store: settings, entitlement, and
  /// billing always live in the real store, even while demo
  /// data is on screen. Null when the page runs on the real
  /// store (and in tests), where [repository] serves both.
  final LogRepository? settingsRepository;

  /// True while the shell is running on the sandboxed demo
  /// dataset, which makes [repository] the demo store; gates
  /// the Reset demo data action below (2026-11-10). It is a
  /// shell-supplied fact, never inferred from settings, so
  /// the reset can only be offered when this page's data
  /// really is the demo sandbox.
  final bool demoDataActive;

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
  /// Settings, entitlement, and billing read and write the
  /// real store even when this page is showing demo data.
  LogRepository get _settings => widget.settingsRepository ?? widget.repository;

  AllergyProfile? _profile;
  StreamSubscription<AllergyProfile>? _sub;
  StreamSubscription<String?>? _tierSub;
  StreamSubscription<String?>? _guidedSub;
  final TextEditingController _customController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  StreamSubscription<String?>? _nameSub;
  bool _saving = false;
  bool _guidedMode = false;
  Entitlement _entitlement = const Entitlement();
  bool _demoEnabled = false;
  Set<String> _demoPackIds = const {};
  DemoTier _demoTier = DemoTier.none;
  StreamSubscription<String?>? _demoEnabledSub;
  StreamSubscription<String?>? _demoPacksSub;
  StreamSubscription<String?>? _demoTierSub;
  StreamSubscription<String?>? _activePacksSub;
  Set<String> _activePackIds = const {};
  StreamSubscription<String?>? _yaoAutoGroupSub;
  bool _yaoAutoGroup = false;

  PackDemoState get _demoState => PackDemoState(
    enabled: _demoEnabled,
    activePackIds: _demoPackIds,
    tier: _demoTier,
  );

  String _demoTierLabel(AppStrings s, DemoTier tier) => switch (tier) {
    DemoTier.none => s.demoTierNoneLabel,
    DemoTier.plus => const Entitlement(
      tier: EntitlementTier.plus,
    ).labelFor(s.isSpanish),
    DemoTier.lifetime => const Entitlement(
      tier: EntitlementTier.lifetime,
    ).labelFor(s.isSpanish),
  };

  @override
  void initState() {
    super.initState();
    _guidedSub = _settings.watchSetting('guided_mode').listen((v) {
      if (mounted) setState(() => _guidedMode = v == 'true');
    });
    _nameSub = _settings.watchSetting('patient_display_name').listen((v) {
      if (!mounted) return;
      final name = v ?? '';
      if (_nameController.text != name) _nameController.text = name;
    });
    _sub = widget.repository.watchProfile().listen((p) {
      if (mounted) {
        setState(() => _profile = p);
        unawaited(_loadActivePackIds(p));
      }
    });
    _tierSub = _settings.watchSetting(kEntitlementTierKey).listen((tier) {
      if (mounted) {
        setState(() {
          _entitlement = Entitlement(tier: EntitlementTier.fromStorage(tier));
        });
      }
    });
    _demoEnabledSub = _settings.watchSetting(kDemoModeEnabledKey).listen((v) {
      if (mounted) setState(() => _demoEnabled = v == 'true');
    });
    _demoPacksSub = _settings.watchSetting(kDemoActivePackIdsKey).listen((v) {
      if (mounted) setState(() => _demoPackIds = decodeDemoPackIds(v));
    });
    _demoTierSub = _settings.watchSetting(kDemoTierKey).listen((v) {
      if (mounted) setState(() => _demoTier = DemoTier.fromStorage(v));
    });
    _activePacksSub = _settings.watchSetting(kActivePackIdsKey).listen((v) {
      if (mounted) {
        setState(
          () => _activePackIds = ActivePackSet.fromSettings(
            packIdsRaw: v,
            primaryPackId: _profile?.packId ?? 'celiac',
          ).packIds,
        );
      }
    });
    _yaoAutoGroupSub = _settings.watchSetting('yao_episode_auto_group').listen((
      v,
    ) {
      if (mounted) setState(() => _yaoAutoGroup = v == 'true');
    });
  }

  Future<void> _openPlus() =>
      PlusPage.open(context, settings: _settings, demoState: _demoState);

  /// The universal import, opened from the Import records tile
  /// below: portal PDFs, pill bottles, pharmacy sheets, and care
  /// documents, all landing on the import's own review screen.
  /// Same open-and-report pattern as the Care tab's entry point.
  Future<void> _openImport() async {
    final result = await Navigator.of(context).push<UniversalImportResult>(
      MaterialPageRoute(
        builder: (_) => UniversalImportPage(repository: widget.repository),
      ),
    );
    if (!mounted || result == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.documents > 0
              ? context.strings.documentSavedSnack
              : result.careTeam > 0
              ? context.strings.importedSnack(
                  result.medications,
                  result.careTeam,
                )
              : context.strings.importedMedicationsSnack(result.medications),
        ),
      ),
    );
  }

  /// The active-pack set as the toggles see it: the persisted set,
  /// defaulting to the profile's primary pack before the first load
  /// lands (the same default [ActivePackSet] uses).
  Set<String> _currentActivePackIds(AllergyProfile profile) =>
      _activePackIds.isEmpty ? {profile.packId} : _activePackIds;

  Future<void> _loadActivePackIds(AllergyProfile profile) async {
    final set = await _settings.getActivePackSet(profile.packId);
    if (!mounted) return;
    setState(() => _activePackIds = set.packIds);
  }

  /// Per-pack toggle (T3, scope §4.6): toggling one pack never
  /// touches the others. Toggling off is always free; the only
  /// refusal is the last-pack guard. Toggling on consults
  /// [canTogglePackOn], which is dormant while everything is free
  /// for now (Tony, 2026-11-22) and stays wired for later.
  Future<void> _onPackToggle(
    AllergyProfile profile,
    ConditionPack pack,
    bool on,
  ) async {
    if (_saving) return;
    final current = _currentActivePackIds(profile);
    if (!on && !canTogglePackOff(current, pack.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.strings.lastPackGuardMessage)),
      );
      return;
    }
    if (on &&
        !canTogglePackOn(
          _entitlement,
          packId: pack.id,
          activePackIds: current,
          demo: _demoState,
        )) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.strings.packPartOfPlusSnack)),
      );
      unawaited(_openPlus());
      return;
    }
    final next = ActivePackSet(packIds: current).withPackToggled(pack.id, on);
    setState(() => _activePackIds = next.packIds);
    await _settings.setActivePackSet(next);
    // Keep packId as the primary: the first active pack in display
    // order (scope §4.2). The Log pages read the set; everything
    // still reading the single packId follows the primary.
    final packs = packsForIds(next.packIds);
    final primary = packs.isEmpty ? profile.packId : packs.first.id;
    if (primary != profile.packId) {
      await widget.repository.saveProfile(profile.copyWith(packId: primary));
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _tierSub?.cancel();
    _demoEnabledSub?.cancel();
    _demoPacksSub?.cancel();
    _demoTierSub?.cancel();
    _activePacksSub?.cancel();
    _yaoAutoGroupSub?.cancel();
    _guidedSub?.cancel();
    _nameSub?.cancel();
    _customController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _setGuidedMode(bool value) async {
    setState(() => _guidedMode = value);
    await _settings.setSetting('guided_mode', value ? 'true' : 'false');
  }

  /// The Yao Stripe's auto-grouping toggle (Q12.3): when on, the
  /// Episodes page stores new episode clusters as confirmed instead
  /// of suggesting them for review.
  Future<void> _setYaoAutoGroup(bool value) async {
    setState(() => _yaoAutoGroup = value);
    await _settings.setSetting(
      'yao_episode_auto_group',
      value ? 'true' : 'false',
    );
  }

  Future<void> _setDemoEnabled(bool value) async {
    setState(() => _demoEnabled = value);
    await _settings.setSetting(kDemoModeEnabledKey, value ? 'true' : 'false');
  }

  Future<void> _toggleDemoPack(String packId, bool on) async {
    final next = _demoState.withPackToggled(packId, on).activePackIds;
    setState(() => _demoPackIds = next);
    await _settings.setSetting(kDemoActivePackIdsKey, encodeDemoPackIds(next));
  }

  Future<void> _clearDemoPacks() async {
    setState(() => _demoPackIds = const {});
    await _settings.setSetting(kDemoActivePackIdsKey, '');
  }

  /// Reset demo data: replace the demo store's contents with
  /// a fresh copy of the modeled dataset. Offered only while
  /// the shell is actually running on the demo store (see
  /// [demoDataActive]), and guarded by the demo seed marker,
  /// so it can never run against the real store: a store
  /// without the marker is not a demo store.
  Future<void> _resetDemoData() async {
    final s = context.strings;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.demoResetTitle),
        content: Text(s.demoResetBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(s.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(s.demoResetDataLabel),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    if (await widget.repository.getSetting(PackDemoData.markerKey) != 'true') {
      return;
    }
    await PackDemoData.resetToSeed(widget.repository);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(s.demoResetDoneSnack)));
  }

  Future<void> _setDemoTier(DemoTier tier) async {
    setState(() => _demoTier = tier);
    await _settings.setSetting(kDemoTierKey, tier.storageKey);
  }

  Future<void> _save(AllergyProfile profile) async {
    setState(() {
      _profile = profile;
      _saving = true;
    });
    await widget.repository.saveProfile(profile);
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.strings.profileSavedSnack)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = context.strings;
    final profile = _profile;
    if (profile == null) {
      return Scaffold(
        appBar: AppBar(title: Text(s.allergyProfileTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final activeIds = _currentActivePackIds(profile);
    final activePacks = packsForIds(activeIds);
    final activeLine = activePacks.isEmpty
        ? s.profilePackActive(packById(profile.packId).name)
        : activePacks.length == 1
        ? s.profilePackActive(activePacks.first.name)
        : s.profilePacksActiveCount(activePacks.length);
    return Scaffold(
      appBar: AppBar(title: Text(s.allergyProfileTitle)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          pageBottomInset(context, AppSpacing.lg),
        ),
        children: [
          // Allergy profile summary (design): the active pack and
          // what the scanner is watching, from the real profile. The
          // detailed allergen switches stay below on this page.
          Card(
            child: ListTile(
              leading: const Icon(Icons.shield_outlined),
              title: Text(s.allergyProfileTitle),
              subtitle: Text(
                '$activeLine '
                '${s.profileWatching(profile.activeDefs.map((d) => d.labelFor(s.isSpanish)).join(', '))}'
                '${profile.customAllergens.isEmpty ? '' : s.profilePlusCustom(profile.customAllergens.length)}',
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          // Patient name for reports (scenario test, 2026-12-06:
          // reports printed a hardcoded "Patient: Me"). Stored
          // only in the on-device settings; blank prints no name.
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: s.profileNameTitle,
                  helperText: s.profileNameHint,
                  border: const OutlineInputBorder(),
                ),
                onSubmitted: (value) =>
                    _settings.setSetting('patient_display_name', value.trim()),
                onTapOutside: (_) => _settings.setSetting(
                  'patient_display_name',
                  _nameController.text.trim(),
                ),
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
              borderRadius: BorderRadius.circular(context.tokens.cardRadius),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.workspace_premium_outlined,
                          color: context.tokens.onTerracotta,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        // Expanded so the title wraps inside the
                        // card at 200 percent text instead of
                        // overflowing the row (2026-11-09).
                        Expanded(
                          child: Text(
                            s.plusTitle,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: context.tokens.onTerracotta,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      _entitlement.isPlus
                          ? s.plusCardActive(_entitlement.labelFor(s.isSpanish))
                          : s.plusCardBody,
                      style: TextStyle(color: context.tokens.onTerracotta),
                    ),
                    if (!_entitlement.isPlus) ...[
                      const SizedBox(height: AppSpacing.md),
                      // A Wrap, not a Row (accessibility pass
                      // 2026-11-09): the two intrinsic-width pills
                      // overflowed the card at 200 percent text.
                      // Same pills, allowed to stack.
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          _pricePill(context, s.priceYearlyLabel),
                          _pricePill(context, s.priceLifetimeLabel),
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
              child: Text(s.restorePurchases),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(s.conditionPacksTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(s.conditionPacksBody),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: Column(
              children: [
                for (final pack in allPacks)
                  _packTile(context, s, profile, pack),
                // Yao Stripe setting (Q12.3, Tony 2026-11-23): fully
                // automatic episode grouping instead of suggestions.
                if (_currentActivePackIds(profile).contains('yao'))
                  SwitchListTile(
                    secondary: const Icon(Icons.date_range),
                    title: Text(s.episodesAutoGroup),
                    subtitle: Text(s.episodesAutoGroupBody),
                    value: _yaoAutoGroup,
                    onChanged: _setYaoAutoGroup,
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          // Demo mode (2026-11-09): preview packs on this device
          // without buying Plus. Each pack is a toggle; picking a
          // second pack adds it. The entitlement overlay lives in
          // entitlement.dart and never writes a purchase record,
          // and while demo mode is on the app runs on the
          // sandboxed modeled dataset, not the real logs.
          Text(s.demoModeTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(s.demoModeBody),
          const SizedBox(height: AppSpacing.sm),
          SwitchListTile(
            title: Text(s.demoModeSwitchLabel),
            subtitle: _demoEnabled
                ? Text(s.demoActiveCountLine(_demoPackIds.length))
                : null,
            value: _demoEnabled,
            onChanged: _setDemoEnabled,
            contentPadding: EdgeInsets.zero,
          ),
          if (_demoEnabled)
            Card(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.xs,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        s.demoTierTitle,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                  ),
                  for (final tier in DemoTier.values)
                    ListTile(
                      leading: Icon(
                        _demoTier == tier
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                      ),
                      title: Text(_demoTierLabel(s, tier)),
                      selected: _demoTier == tier,
                      onTap: () => _setDemoTier(tier),
                    ),
                  const Divider(height: 1),
                  for (final pack in allPacks)
                    SwitchListTile(
                      title: Text(pack.name),
                      subtitle: _demoPackIds.contains(pack.id)
                          ? Text(s.chipDemoLabel)
                          : null,
                      value: _demoPackIds.contains(pack.id),
                      onChanged: (on) => _toggleDemoPack(pack.id, on),
                    ),
                  if (_demoPackIds.isNotEmpty)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _clearDemoPacks,
                        child: Text(s.demoClearAllLabel),
                      ),
                    ),
                  if (widget.demoDataActive)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _resetDemoData,
                        child: Text(s.demoResetDataLabel),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
          Text(s.appThemeTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(s.appThemeBody),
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
                    s.currentThemeLine(
                      widget.themeId.localizedName(s.isSpanish),
                    ),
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
              ButtonSegment(value: AppLanguage.english, label: Text('English')),
              ButtonSegment(value: AppLanguage.spanish, label: Text('Español')),
            ],
            selected: {widget.language},
            onSelectionChanged: (selection) =>
                widget.onLanguageChanged?.call(selection.first),
            style: SegmentedButton.styleFrom(minimumSize: const Size(0, 48)),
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
          // Import & export live here in Settings (field report
          // 2026-11-07: the import card came off Today): records
          // come in through the universal import; the Doctor Report
          // and the encrypted backup are the way out.
          Card(
            child: ListTile(
              leading: const Icon(Icons.upload_file),
              title: Text(context.strings.importFromMychart),
              subtitle: Text(context.strings.importCardBody),
              trailing: const Icon(Icons.chevron_right),
              onTap: _openImport,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: ListTile(
              leading: const Icon(Icons.description_outlined),
              title: Text(s.doctorReportCardTitle),
              subtitle: Text(s.doctorReportCardBody),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: ListTile(
              leading: const Icon(Icons.backup_outlined),
              title: Text(s.backupCardTitle),
              subtitle: Text(s.backupCardBody),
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
                MaterialPageRoute<void>(
                  builder: (_) => PrivacyPage(repository: widget.repository),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          // One watchlist section per active pack with a watchlist
          // (T4, scope §4.3): each pack keeps its own category
          // grouping, headed by its name, rather than a single
          // merged list. A pack with no watchlist shows nothing.
          if (packsWithWatchlist(activeIds).isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(s.histamineWatchlistTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(s.histamineWatchlistBody),
            for (final pack in packsWithWatchlist(activeIds)) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(pack.name, style: theme.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              WatchlistSection(repository: widget.repository, pack: pack),
            ],
          ],
          const SizedBox(height: AppSpacing.lg),
          Text(s.watchAllergensTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(s.watchAllergensBody),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: Column(
              children: [
                for (final def in allergenCatalog)
                  CheckboxListTile(
                    title: Text(def.labelFor(s.isSpanish)),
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
          Text(s.customEntriesTitle, style: theme.textTheme.titleMedium),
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
                  labelText: s.addAllergenLabel,
                  hintText: s.addAllergenHint,
                  onSubmitted: (_) => _addCustom(profile),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              FilledButton(
                onPressed: _saving ? null : () => _addCustom(profile),
                child: Text(s.addAction),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(s.profilePrivacyNote),
        ],
      ),
    );
  }

  /// One row of the Condition packs card (T3): a per-pack toggle,
  /// reusing the demo section's exact pattern — a [SwitchListTile]
  /// whose subtitle carries the same Active / Plus / DEMO marker
  /// the old tap-to-switch rows showed as a trailing chip. The
  /// switch itself is the active indicator; toggling one pack
  /// never touches the others.
  Widget _packTile(
    BuildContext context,
    AppStrings s,
    AllergyProfile profile,
    ConditionPack pack,
  ) {
    final demoMarked =
        _demoState.grantsAccessTo(pack.id) &&
        packRequiresPlus(pack.id) &&
        !_entitlement.isPlus;
    final isActive = _currentActivePackIds(profile).contains(pack.id);
    final marker = isActive
        ? s.chipActiveLabel
        : demoMarked
        ? s.chipDemoLabel
        : packRequiresPlus(pack.id) && !_entitlement.isPlus
        ? s.chipPlusLabel
        : null;
    return SwitchListTile(
      secondary: const Icon(Icons.shield_outlined),
      title: Text(pack.name),
      subtitle: Text(
        '${s.packContentsLine(pack.symptomOptions.length, pack.factorOptions.length, packRequiresPlus(pack.id))}'
        '${marker == null ? '' : ' $marker'}',
      ),
      value: isActive,
      onChanged: (on) => _onPackToggle(profile, pack, on),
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
          // accentText: the terracotta token itself fell under
          // 4.5:1 on this surface in four of six combinations.
          color: context.tokens.accentText,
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
