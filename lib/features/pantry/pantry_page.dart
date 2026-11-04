import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/allergy_profile.dart';
import '../../core/models/product.dart';
import '../../theme.dart';
import '../../theme/zebra_mascot.dart';
import '../import/import_pantry_photo_page.dart';
import '../voice/voice_text_field.dart';
import '../recipes/recipes_page.dart';
import '../scan/scan_page.dart';
import '../scan/verdict_engine.dart';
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
    final name = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => ImportPantryPhotoPage(repository: widget.repository),
      ),
    );
    if (name != null) _snack('Added to pantry: $name');
  }

  Future<void> _manualAdd() async {
    final saved = await _showItemDialog(context, title: 'Add an item');
    if (saved == null) return;
    await widget.repository.addPantryItem(
      name: saved.name,
      quantity: saved.quantity,
      expiryDate: saved.expiryDate,
    );
    _snack('Added to pantry: ${saved.name}');
  }

  Future<void> _edit(PantryItem item) async {
    final saved = await _showItemDialog(
      context,
      title: 'Edit item',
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
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: quantityController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Quantity'),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      expiry == null
                          ? 'No expiry date'
                          : 'Expires ${_formatDate(expiry!)}',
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
                    child: const Text('Set date'),
                  ),
                  if (expiry != null)
                    TextButton(
                      onPressed: () => setDialogState(() => expiry = null),
                      child: const Text('Clear'),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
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
              child: const Text('Save'),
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
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text('Pantry', style: theme.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'What is on hand at home. Scan a product to add it with '
              'its label check, or add items by hand.',
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _scanToAdd,
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text('Scan to add'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _manualAdd,
                    icon: const Icon(Icons.add),
                    label: const Text('Add by hand'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: _photoImport,
              icon: const Icon(Icons.photo_camera),
              label: const Text('Import from a packaging photo'),
            ),
            const SizedBox(height: AppSpacing.sm),
            Card(
              child: ListTile(
                leading: const Icon(Icons.menu_book),
                title: const Text('Recipes'),
                subtitle: const Text(
                  'Saved recipes, by hand or from a cookbook photo',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => RecipesPage(repository: widget.repository),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            VoiceTextField(
              controller: _searchController,
              labelText: 'Search your pantry',
              hintText: 'e.g. rice flour',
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
                for (final facet in _facets)
                  ChoiceChip(
                    label: Text(facet),
                    selected: _facet == facet,
                    onSelected: (_) => setState(() => _facet = facet),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            if (items.isEmpty)
              const Column(
                children: [
                  ZebraMascot(size: 110),
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    'Nothing in the pantry yet. Scan a staple you keep '
                    'at home, or add it by hand.',
                    textAlign: TextAlign.center,
                  ),
                ],
              )
            else if (visible.isEmpty)
              const Text(
                'Nothing in the pantry matches that search or group yet.',
              )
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
                  tooltip: 'Edit',
                  onPressed: () => _edit(item),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Delete',
                  onPressed: () async {
                    await widget.repository.deletePantryItem(item.id);
                    _snack('Removed: ${item.name}');
                  },
                ),
              ],
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  tooltip: 'One less',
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
                  tooltip: 'One more',
                  onPressed: () =>
                      widget.repository.adjustPantryQuantity(item.id, 1),
                ),
                const Spacer(),
                if (item.expiryDate != null)
                  Text(
                    expired
                        ? 'Expired ${_formatDate(item.expiryDate!)}'
                        : 'Expires ${_formatDate(item.expiryDate!)}',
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
    final ink = context.tokens.ink;
    final shown = lowItems
        .take(3)
        .map((i) => '${i.name} (${i.quantityLabel} left)')
        .join(', ');
    final more = lowItems.length > 3
        ? ', and ${lowItems.length - 3} more'
        : '';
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
                    'Running low',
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
    if (item.barcode == null) {
      return item.quantity <= 1
          ? _pill(context, 'Low', context.tokens.mustard, context.tokens.ink)
          : const SizedBox.shrink();
    }
    return FutureBuilder<CachedProduct?>(
      future: widget.repository.cachedProduct(item.barcode!),
      builder: (context, snapshot) {
        final product = snapshot.data;
        if (product == null) {
          return item.quantity <= 1
              ? _pill(
                  context, 'Low', context.tokens.mustard, context.tokens.ink)
              : const SizedBox.shrink();
        }
        final verdict = const VerdictEngine().evaluate(
          product.label,
          _profile,
        );
        return switch (verdict.level) {
          VerdictLevel.contains => _pill(
              context, 'Contains', context.tokens.terracotta, Colors.white),
          VerdictLevel.caution => _pill(
              context, 'Caution', context.tokens.mustard, context.tokens.ink),
          VerdictLevel.noListedFound => item.quantity <= 1
              ? _pill(context, 'Low', context.tokens.mustard,
                  context.tokens.ink)
              : _pill(
                  context,
                  'No listed',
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
    return FutureBuilder<CachedProduct?>(
      future: widget.repository.cachedProduct(item.barcode!),
      builder: (context, snapshot) {
        final product = snapshot.data;
        if (product == null) {
          return const Text('No label data saved for this item yet.');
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
        return Row(
          children: [
            Icon(Icons.label_outline, size: 18, color: color),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                verdict.headline,
                style: TextStyle(color: color, fontWeight: FontWeight.w600),
              ),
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
