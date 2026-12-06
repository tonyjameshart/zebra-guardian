import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/a11y.dart';
import '../../core/database/log_repository.dart';
import '../../core/models/allergy_profile.dart';
import '../../core/models/product.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../../theme/zebra_mascot.dart';
import '../import/import_pantry_photo_page.dart';
import '../import/import_receipt_page.dart';
import '../recipes/recipes_page.dart';
import '../scan/scan_page.dart';
import '../scan/trusted_product.dart';
import '../scan/verdict_engine.dart';
import '../scan/verdict_provenance.dart';
import '../voice/voice_text_field.dart';
import 'pantry.dart';
import 'shopping_list_page.dart';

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
  String? _category;
  PantrySort _sort = PantrySort.name;
  static const List<String> _facets = [
    'All',
    'Low stock',
    'Expiring',
    'Scanned',
    'By hand',
  ];

  bool _matches(PantryItem item) {
    return switch (_facet) {
      'Low stock' => item.quantity <= 1,
      'Expiring' =>
        item.expiryDate != null &&
            item.expiryDate!.isBefore(
              DateTime.now().add(const Duration(days: 30)),
            ),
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
    // Speak the outcome too: SnackBars are easy to miss with
    // TalkBack (accessibility pass 2026-11-09).
    announceForScreenReader(context, message);
  }

  Future<void> _scanToAdd() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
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

  Future<void> _receiptImport() async {
    final s = context.strings;
    final count = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (_) => ImportReceiptPage(repository: widget.repository),
      ),
    );
    if (count != null && count > 0) {
      _snack(s.receiptAddedSnack(count));
    }
  }

  Future<void> _manualAdd() async {
    final s = context.strings;
    final saved = await _showItemDialog(context, title: s.addItemTitle);
    if (saved == null) return;
    await widget.repository.addPantryItem(
      name: saved.name,
      quantity: saved.quantity,
      expiryDate: saved.expiryDate,
      category: saved.category,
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
        category: saved.category,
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
    var category = initial?.category ?? 'Other';
    // Inline error for the one required field: an empty name used
    // to make Save silently do nothing (accessibility pass
    // 2026-11-09). The error sits on the field, in text.
    String? nameError;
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
                decoration: InputDecoration(
                  labelText: s.nameLabel,
                  errorText: nameError,
                ),
                onChanged: (_) {
                  if (nameError != null) {
                    setDialogState(() => nameError = null);
                  }
                },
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
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: category,
                decoration: InputDecoration(labelText: s.categoryLabel),
                items: kPantryCategories.map((cat) {
                  final idx = kPantryCategories.indexOf(cat);
                  return DropdownMenuItem(
                    value: cat,
                    child: Text(s.pantryCategories[idx]),
                  );
                }).toList(),
                onChanged: (val) =>
                    setDialogState(() => category = val ?? 'Other'),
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
                if (name.isEmpty) {
                  setDialogState(() => nameError = s.itemNameRequiredError);
                  return;
                }
                final quantity =
                    double.tryParse(quantityController.text.trim()) ?? 1;
                Navigator.of(dialogContext).pop(
                  _ItemDraft(
                    name: name,
                    quantity: quantity <= 0 ? 1 : quantity,
                    expiryDate: expiry,
                    category: category,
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
        final visible = applyPantryView(
          items.where(_matches),
          query: _query,
          category: _category,
          sort: _sort,
        );
        final lowItems = items.where((i) => i.quantity <= 1).toList();
        final s = context.strings;
        return ListView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            pageBottomInset(context, AppSpacing.lg),
          ),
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
            OutlinedButton.icon(
              onPressed: _receiptImport,
              icon: const Icon(Icons.receipt_long),
              label: Text(s.importReceiptTitle),
            ),
            const SizedBox(height: AppSpacing.sm),
            Card(
              child: ListTile(
                leading: const Icon(Icons.menu_book),
                title: Text(s.recipesTitle),
                subtitle: Text(s.recipesCardSubtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => RecipesPage(repository: widget.repository),
                  ),
                ),
              ),
            ),
            if (items.any((i) => i.expiryDate != null)) ...[
              _useFirstSection(context, items),
              const SizedBox(height: AppSpacing.lg),
            ],
            const SizedBox(height: AppSpacing.lg),
            _safeListSection(context),
            const SizedBox(height: AppSpacing.lg),
            Card(
              child: ListTile(
                leading: const Icon(Icons.shopping_cart_outlined),
                title: Text(s.shoppingListTitle),
                subtitle: Text(s.shoppingListBody),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        ShoppingListPage(repository: widget.repository),
                  ),
                ),
              ),
            ),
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
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _category,
                    decoration: InputDecoration(labelText: s.categoryLabel),
                    items: [
                      DropdownMenuItem(
                        value: null,
                        child: Text(s.allCategoriesLabel),
                      ),
                      for (int i = 0; i < kPantryCategories.length; i++)
                        DropdownMenuItem(
                          value: kPantryCategories[i],
                          child: Text(s.pantryCategories[i]),
                        ),
                    ],
                    onChanged: (val) => setState(() => _category = val),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: DropdownButtonFormField<PantrySort>(
                    isExpanded: true,
                    initialValue: _sort,
                    decoration: InputDecoration(labelText: s.sortByLabel),
                    items: PantrySort.values
                        .map(
                          (srt) => DropdownMenuItem(
                            value: srt,
                            child: Text(s.pantrySorts[srt.index]),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _sort = val);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            if (items.isEmpty)
              Column(
                children: [
                  const ZebraMascot(size: 110),
                  const SizedBox(height: AppSpacing.sm),
                  Text(s.pantryEmpty, textAlign: TextAlign.center),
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

  Widget _useFirstSection(BuildContext context, List<PantryItem> items) {
    final s = context.strings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.useFirstTitle, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Text(s.useFirstBody),
        const SizedBox(height: AppSpacing.sm),
        for (final item in useFirstOrder(
          items,
        ).where((i) => i.expiryDate != null)) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Expanded(child: Text(item.name)),
                  Text(
                    item.quantityLabel,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(child: _expiryText(context, item)),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ],
    );
  }

  Widget _expiryText(BuildContext context, PantryItem item) {
    final s = context.strings;
    final state = pantryExpiryState(item, DateTime.now());
    switch (state) {
      case PantryExpiryState.expired:
        return Text(
          s.expiredOn(_formatDate(item.expiryDate!)),
          style: TextStyle(
            color: Theme.of(context).colorScheme.error,
            fontWeight: FontWeight.w600,
          ),
        );
      case PantryExpiryState.expiringSoon:
        return _pill(
          context,
          '${s.expiringSoonLabel} ${s.expiresOn(_formatDate(item.expiryDate!))}',
          context.tokens.mustard,
          context.tokens.ink,
        );
      case PantryExpiryState.ok:
      case PantryExpiryState.noDate:
        return Text(s.expiresOn(_formatDate(item.expiryDate!)));
    }
  }

  /// One card per pantry item. The cached label product is fetched once
  /// here and handed to the status pill and the verdict line, so a
  /// barcode item costs one cache read instead of two.
  Widget _itemCard(BuildContext context, PantryItem item) {
    Widget card(CachedProduct? product) {
      final theme = Theme.of(context);
      final expired =
          item.expiryDate != null && item.expiryDate!.isBefore(DateTime.now());
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(item.name, style: theme.textTheme.titleMedium),
                  ),
                  _statusPill(context, item, product),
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
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  _categoryLabelFor(item),
                  style: theme.textTheme.bodySmall,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    tooltip: context.strings.oneLessTooltip,
                    onPressed: item.quantity <= 0
                        ? null
                        : () => widget.repository.adjustPantryQuantity(
                            item.id,
                            -1,
                          ),
                  ),
                  Text(item.quantityLabel, style: theme.textTheme.titleMedium),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    tooltip: context.strings.oneMoreTooltip,
                    onPressed: () =>
                        widget.repository.adjustPantryQuantity(item.id, 1),
                  ),
                  Spacer(),
                  TextButton.icon(
                    icon: const Icon(Icons.restaurant_outlined),
                    label: Text(context.strings.useAction),
                    onPressed: item.quantity <= 0
                        ? null
                        : () async {
                            final msg = context.strings.usedOneSnack(item.name);
                            await widget.repository.usePantryItem(item.id);
                            _snack(msg);
                          },
                  ),
                ],
              ),
              // The expiry line gets its own row (accessibility pass
              // 2026-11-09): sharing a row with the steppers left it
              // no room to flex, and at 200 percent text it overflowed
              // the card. Same words, same styling, its own line.
              if (item.expiryDate != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(
                    expired
                        ? context.strings.expiredOn(
                            _formatDate(item.expiryDate!),
                          )
                        : context.strings.expiresOn(
                            _formatDate(item.expiryDate!),
                          ),
                    style: TextStyle(
                      color: expired ? theme.colorScheme.error : null,
                      fontWeight: expired ? FontWeight.w600 : null,
                    ),
                  ),
                ),
              if (item.barcode != null) _verdictLine(context, item, product),
            ],
          ),
        ),
      );
    }

    if (item.barcode == null) return card(null);
    return FutureBuilder<CachedProduct?>(
      future: widget.repository.cachedProduct(item.barcode!),
      builder: (context, snapshot) => card(snapshot.data),
    );
  }

  String _categoryLabelFor(PantryItem item) {
    final idx = kPantryCategories.indexOf(item.category);
    if (idx >= 0) return context.strings.pantryCategories[idx];
    return item.category;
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
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ShoppingListPage(repository: widget.repository),
        ),
      ),
      child: Card(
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
                      style: Theme.of(
                        context,
                      ).textTheme.titleMedium?.copyWith(color: ink),
                    ),
                    Text(
                      '$shown$more',
                      // Full ink: the old 75 percent blend fell under
                      // 4.5:1 on mustard in four of six themes.
                      style: TextStyle(color: ink),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: ink),
            ],
          ),
        ),
      ),
    );
  }

  /// Status pill on an item row (design): the label verdict for a
  /// scanned item, or Low for anything down to its last one.
  /// Priority: Contains, then Caution, then Low, then the clean
  /// label result. The clean pill says "No listed", never "safe".
  Widget _statusPill(
    BuildContext context,
    PantryItem item,
    CachedProduct? product,
  ) {
    final s = context.strings;
    if (item.barcode == null || product == null) {
      return item.quantity <= 1
          ? _pill(
              context,
              s.pillLow,
              context.tokens.mustard,
              context.tokens.ink,
            )
          : const SizedBox.shrink();
    }
    final verdict = const VerdictEngine().evaluate(product.label, _profile);
    return switch (verdict.level) {
      VerdictLevel.contains => _pill(
        context,
        s.pillContains,
        context.tokens.terracotta,
        context.tokens.onTerracotta,
      ),
      VerdictLevel.caution => _pill(
        context,
        s.pillCaution,
        context.tokens.mustard,
        context.tokens.ink,
      ),
      VerdictLevel.noListedFound =>
        item.quantity <= 1
            ? _pill(
                context,
                s.pillLow,
                context.tokens.mustard,
                context.tokens.ink,
              )
            : _pill(
                context,
                s.pillNoListed,
                Theme.of(context).colorScheme.secondaryContainer,
                Theme.of(context).colorScheme.onSecondaryContainer,
              ),
    };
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
        // 12sp, not 11sp (UI assessment, 2026-12-06): the pills
        // sat below the app's own 12sp small-text floor.
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }

  /// The label-language verdict for a scanned item, from the cached
  /// label data and the current profile. Same words as the scanner.
  Widget _verdictLine(
    BuildContext context,
    PantryItem item,
    CachedProduct? product,
  ) {
    final s = context.strings;
    if (product == null) {
      return Text(s.noLabelDataYet);
    }
    final verdict = const VerdictEngine().evaluate(product.label, _profile);
    final theme = Theme.of(context);
    final color = switch (verdict.level) {
      VerdictLevel.contains => theme.colorScheme.error,
      VerdictLevel.caution => context.tokens.caution,
      VerdictLevel.noListedFound => theme.colorScheme.primary,
    };
    // Same display rule as the scanner: the headline renders in
    // the app language; the engine's canonical headline is what
    // stored meal notes keep.
    final headline = localizedVerdictHeadline(s, verdict);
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
                style: TextStyle(color: color, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        // Why this verdict (v17 change set 4): the same shown
        // work as the scanner, under the pantry verdict line.
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text(s.whyThisVerdict, style: theme.textTheme.bodyMedium),
          children: [
            ...provenanceFactRows(
              s,
              verdict: verdict,
              label: product.label,
              profile: _profile,
              fetchedAt: product.fetchedAt,
              rowPadding: const EdgeInsets.only(
                top: AppSpacing.xs,
                bottom: AppSpacing.xs,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ItemDraft {
  const _ItemDraft({
    required this.name,
    required this.quantity,
    required this.expiryDate,
    required this.category,
  });

  final String name;
  final double quantity;
  final DateTime? expiryDate;
  final String category;
}
