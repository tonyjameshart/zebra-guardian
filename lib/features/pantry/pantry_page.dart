import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/allergy_profile.dart';
import '../../core/models/product.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../../theme/zebra_mascot.dart';
import '../import/import_pantry_photo_page.dart';
import '../voice/voice_text_field.dart';
import '../recipes/recipes_page.dart';
import '../scan/scan_page.dart';
import '../scan/trusted_product.dart';
import '../scan/verdict_engine.dart';
import '../scan/verdict_provenance.dart';
import 'pantry.dart';

/// Pantry: what is on hand. Items arrive by barcode scan (with the
/// same label-language verdict the scanner shows, computed from the
/// cached label data and the user's profile) or by manual entry.
/// Quantities adjust with steppers; items can be edited and deleted.
class PantryPage extends StatefulWidget {
  const PantryPage({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<PantryPage> createState() => _PantryPageState();
}

class _PantryPageState extends State<PantryPage> {
  AllergyProfile _profile = AllergyProfile.defaults();
  StreamSubscription<AllergyProfile>? _profileSub;

  // Search + facet state for the design's pantry controls. The app
  // has no category field on pantry items, so the chips are real
  // inventory facets derived from quantity, expiry and origin,
  // not invented categories.
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _facet = 'All';
  static const List<String> _facets = [
    'All',
    'Low stock',
    'Expiring',
    'Scanned',
    'By hand',
  ];

  bool _matches(PantryItem item) {
    if (_query.isNotEmpty && !item.name.toLowerCase().contains(_query)) {
      return false;
    }
    return switch (_facet) {
      'Low stock' => item.quantity <= 1,
      'Expiring' => item.expiryDate != null &&
          item.expiryDate!
              .isBefore(DateTime.now().add(const Duration(days: 30))),
      'Scanned' => item.barcode != null,
      'By hand' => item.barcode == null,
      _ => true,
    };
  }

  @override
  void initState() {
    super.initState();
    _profileSub = widget.repository.watchProfile().listen((p) {
      if (mounted) setState(() => _profile = p);
    });
  }

  @override
  void dispose() {
    _profileSub?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _scanToAdd() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ScanPage(
          repository: widget.repository,
          onAddToPantry: (product, verdict) async {
            await widget.repository.addPantryItem(
              name: product.displayName,
              barcode: product.barcode,
            );
          },
        ),
      ),
    );
  }

  Future<void> _photoImport() async {
    final s = context.strings;
    final name = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => ImportPantryPhotoPage(repository: widget.repository),
      ),
    );
    if (name != null) _snack(s.addedToPantry(name));
  }

  Future<void> _manualAdd() async {
    final s = context.strings;
    final saved = await _showItemDialog(
      context,
      title: s.addItemTitle,
    );
    if (saved == null) return;
    await widget.repository.addPantryItem(
      name: saved.name,
      quantity: saved.quantity,
      expiryDate: saved.expiryDate,
    );
    _snack(s.addedToPantry(saved.name));
  }

  Future<void> _edit(PantryItem item) async {
    final saved = await _showItemDialog(
      context,
      title: context.strings.editItemTitle,
      initial: item,
    );
    if (saved == null) return;
    await widget.repository.updatePantryItem(
      PantryItem(
        id: item.id,
        name: saved.name,
        quantity: saved.quantity,
        barcode: item.barcode,
        expiryDate: saved.expiryDate,
        addedAt: item.addedAt,
      ),
    );
  }

  Future<_ItemDraft?> _showItemDialog(
    BuildContext context, {
    required String title,
    PantryItem? initial,
  }) async {
    final s = context.strings;
    final nameController = TextEditingController(text: initial?.name ?? '');
    final quantityController = TextEditingController(
      text: initial == null ? '1' : initial.quantityLabel,
    );
    DateTime? expiry = initial?.expiryDate;
    final result = await showDialog<_ItemDraft>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                autofocus: initial == null,
                decoration: InputDecoration(labelText: s.nameLabel),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: quantityController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: s.quantityLabel),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      expiry == null
                          ? s.noExpiryDate
                          : s.expiresOn(_formatDate(expiry!)),
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: dialogContext,
                        initialDate: expiry ?? DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setDialogState(() => expiry = picked);
                      }
                    },
                    child: Text(s.setDateAction),
                  ),
                  if (expiry != null)
                    TextButton(
                      onPressed: () => setDialogState(() => expiry = null),
                      child: Text(s.clearAction),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(s.cancelAction),
            ),
            FilledButton(
              onPressed: () {
                final name = nameController.text.trim();
                if (name.isEmpty) return;
                final quantity =
                    double.tryParse(quantityController.text.trim()) ?? 1;
                Navigator.of(dialogContext).pop(
                  _ItemDraft(
                    name: name,
                    quantity: quantity <= 0 ? 1 : quantity,
                    expiryDate: expiry,
                  ),
                );
              },
              child: Text(s.saveAction),
            ),
          ],
        ),
      ),
    );
    nameController.dispose();
    quantityController.dispose();
    return result;
  }

  static String _formatDate(DateTime t) =>
      '${t.year}-${t.month.toString().padLeft(2, '0')}-'
      '${t.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return StreamBuilder<List<PantryItem>>(
      stream: widget.repository.watchPantryItems(),
      builder: (context, snapshot) {
        final items = snapshot.data ?? const <PantryItem>[];
        final visible = items.where(_matches).toList();
        final lowItems = items.where((i) => i.quantity <= 1).toList();
        final s = context.strings;
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text(s.navPantry, style: theme.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            Text(s.pantryBody),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _scanToAdd,
                    icon: const Icon(Icons.qr_code_scanner),
                    label: Text(s.scanToAdd),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _manualAdd,
                    icon: const Icon(Icons.add),
                    label: Text(s.addByHand),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: _photoImport,
              icon: const Icon(Icons.photo_camera),
              label: Text(s.importPackagingPhoto),
            ),
            const SizedBox(height: AppSpacing.sm),
            Card(
              child: ListTile(
                leading: const Icon(Icons.menu_book),
                title: Text(s.recipesTitle),
                subtitle: Text(s.recipesCardSubtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => RecipesPage(repository: widget.repository),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _safeListSection(context),
            const SizedBox(height: AppSpacing.lg),
            VoiceTextField(
              controller: _searchController,
              labelText: s.searchPantryLabel,
              hintText: s.searchPantryHint,
              prefixIcon: const Icon(Icons.search),
              onChanged: (value) => setState(() {
                _query = value.trim().toLowerCase();
              }),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (var i = 0; i < _facets.length; i++)
                  ChoiceChip(
                    label: Text(s.pantryFacets[i]),
                    selected: _facet == _facets[i],
                    onSelected: (_) => setState(() => _facet = _facets[i]),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            if (items.isEmpty)
              Column(
                children: [
                  const ZebraMascot(size: 110),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    s.pantryEmpty,
                    textAlign: TextAlign.center,
                  ),
                ],
              )
            else if (visible.isEmpty)
              Text(s.pantryNoMatch)
            else
              for (final item in visible) ...[
                _itemCard(context, item),
                const SizedBox(height: AppSpacing.sm),
              ],
            if (lowItems.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              _runningLowCard(context, lowItems),
            ],
          ],
        );
      },
    );
  }

  /// The household safe list (v16 change set 2): every product the
  /// user has trusted from the scanner, in one place, each removable
  /// with one tap. Trust is created on the Scan result card; this is
  /// where it is reviewed and revoked.
  Widget _safeListSection(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.safeListTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Text(s.safeListBody),
        const SizedBox(height: AppSpacing.sm),
        StreamBuilder<List<TrustedProduct>>(
          stream: widget.repository.watchTrustedProducts(),
          builder: (context, snapshot) {
            final trusted = snapshot.data ?? const <TrustedProduct>[];
            if (trusted.isEmpty) return Text(s.safeListEmpty);
            return Column(
              children: [
                for (final t in trusted)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.verified_user_outlined),
                      title: Text(t.name),
                      subtitle: Text(s.trustedOn(_formatDate(t.markedAt))),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: s.removeTrustAction,
                        onPressed: () =>
                            widget.repository.untrustProduct(t.barcode),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _itemCard(BuildContext context, PantryItem item) {
    final theme = Theme.of(context);
    final expired = item.expiryDate != null &&
        item.expiryDate!.isBefore(DateTime.now());
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.name,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                _statusPill(context, item),
                const SizedBox(width: AppSpacing.xs),
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: context.strings.editTooltip,
                  onPressed: () => _edit(item),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: context.strings.deleteTooltip,
                  onPressed: () async {
                    final s = context.strings;
                    await widget.repository.deletePantryItem(item.id);
                    _snack(s.removedSnack(item.name));
                  },
                ),
              ],
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  tooltip: context.strings.oneLessTooltip,
                  onPressed: item.quantity <= 0
                      ? null
                      : () => widget.repository
                          .adjustPantryQuantity(item.id, -1),
                ),
                Text(
                  item.quantityLabel,
                  style: theme.textTheme.titleMedium,
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  tooltip: context.strings.oneMoreTooltip,
                  onPressed: () =>
                      widget.repository.adjustPantryQuantity(item.id, 1),
                ),
                const Spacer(),
                if (item.expiryDate != null)
                  Text(
                    expired
                        ? context.strings
                            .expiredOn(_formatDate(item.expiryDate!))
                        : context.strings
                            .expiresOn(_formatDate(item.expiryDate!)),
                    style: TextStyle(
                      color: expired ? theme.colorScheme.error : null,
                      fontWeight: expired ? FontWeight.w600 : null,
                    ),
                  ),
              ],
            ),
            if (item.barcode != null) _verdictLine(context, item),
          ],
        ),
      ),
    );
  }

  /// Running Low card (design), built from real quantities on
  /// hand: anything at one or fewer counts as running low.
  Widget _runningLowCard(BuildContext context, List<PantryItem> lowItems) {
    final s = context.strings;
    final ink = context.tokens.ink;
    final shown = lowItems
        .take(3)
        .map((i) => '${i.name} (${s.leftCount(i.quantityLabel)})')
        .join(', ');
    final more = lowItems.length > 3 ? s.andMore(lowItems.length - 3) : '';
    return Card(
      color: context.tokens.mustard,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(Icons.inventory_2_outlined, color: ink),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.runningLowTitle,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: ink),
                  ),
                  Text(
                    '$shown$more',
                    style: TextStyle(color: ink.withValues(alpha: 0.75)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Status pill on an item row (design): the label verdict for a
  /// scanned item, or Low for anything down to its last one.
  /// Priority: Contains, then Caution, then Low, then the clean
  /// label result. The clean pill says "No listed", never "safe".
  Widget _statusPill(BuildContext context, PantryItem item) {
    final s = context.strings;
    if (item.barcode == null) {
      return item.quantity <= 1
          ? _pill(context, s.pillLow, context.tokens.mustard,
              context.tokens.ink)
          : const SizedBox.shrink();
    }
    return FutureBuilder<CachedProduct?>(
      future: widget.repository.cachedProduct(item.barcode!),
      builder: (context, snapshot) {
        final product = snapshot.data;
        if (product == null) {
          return item.quantity <= 1
              ? _pill(context, s.pillLow, context.tokens.mustard,
                  context.tokens.ink)
              : const SizedBox.shrink();
        }
        final verdict = const VerdictEngine().evaluate(
          product.label,
          _profile,
        );
        return switch (verdict.level) {
          VerdictLevel.contains => _pill(context, s.pillContains,
              context.tokens.terracotta, Colors.white),
          VerdictLevel.caution => _pill(context, s.pillCaution,
              context.tokens.mustard, context.tokens.ink),
          VerdictLevel.noListedFound => item.quantity <= 1
              ? _pill(context, s.pillLow, context.tokens.mustard,
                  context.tokens.ink)
              : _pill(
                  context,
                  s.pillNoListed,
                  Theme.of(context).colorScheme.secondaryContainer,
                  context.tokens.ink,
                ),
        };
      },
    );
  }

  Widget _pill(BuildContext context, String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// The label-language verdict for a scanned item, from the cached
  /// label data and the current profile. Same words as the scanner.
  Widget _verdictLine(BuildContext context, PantryItem item) {
    final s = context.strings;
    return FutureBuilder<CachedProduct?>(
      future: widget.repository.cachedProduct(item.barcode!),
      builder: (context, snapshot) {
        final product = snapshot.data;
        if (product == null) {
          return Text(s.noLabelDataYet);
        }
        final verdict = const VerdictEngine().evaluate(
          product.label,
          _profile,
        );
        final theme = Theme.of(context);
        final color = switch (verdict.level) {
          VerdictLevel.contains => theme.colorScheme.error,
          VerdictLevel.caution => context.tokens.caution,
          VerdictLevel.noListedFound => theme.colorScheme.primary,
        };
        // Same display rule as the scanner: the headline renders in
        // the app language; the engine's canonical headline is what
        // stored meal notes keep.
        final headline = switch (verdict.level) {
          VerdictLevel.contains => s.verdictContains(
              verdict.matches.map((m) => m.allergenLabel).join(', '),
            ),
          VerdictLevel.caution => s.verdictCaution,
          VerdictLevel.noListedFound => s.verdictNoneFound,
        };
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.label_outline, size: 18, color: color),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    headline,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            // Why this verdict (v17 change set 4): the same shown
            // work as the scanner, under the pantry verdict line.
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(
                s.whyThisVerdict,
                style: theme.textTheme.bodyMedium,
              ),
              children: [
                for (final fact in buildProvenanceFacts(
                  verdict: verdict,
                  label: product.label,
                  profile: _profile,
                  fetchedAt: product.fetchedAt,
                ))
                  Padding(
                    padding: const EdgeInsets.only(
                      top: AppSpacing.xs,
                      bottom: AppSpacing.xs,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• '),
                        Expanded(
                          child: Text(provenanceFactText(s, fact)),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _ItemDraft {
  const _ItemDraft({
    required this.name,
    required this.quantity,
    required this.expiryDate,
  });

  final String name;
  final double quantity;
  final DateTime? expiryDate;
}
