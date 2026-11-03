import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/allergy_profile.dart';
import '../../core/models/product.dart';
import '../../theme.dart';
import '../../theme/zebra_mascot.dart';
import '../import/import_pantry_photo_page.dart';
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
            else
              for (final item in items) ...[
                _itemCard(context, item),
                const SizedBox(height: AppSpacing.sm),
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
