import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import 'billing_service.dart';
import 'entitlement.dart';

/// The Plus paywall: what is free, what Plus unlocks, the two store
/// products, and Restore Purchases.
///
/// Honesty rules built into this page:
/// - Logging, scanning, and the basic Doctor Report are free and
///   stay free; the page says so.
/// - Prices come from the store when the store answers. When it
///   does not (a sideloaded or debug build, or store products not
///   created yet), the page shows the plan prices as plan prices
///   and disables buying rather than pretending a purchase can
///   happen.
class PlusPage extends StatefulWidget {
  const PlusPage({
    super.key,
    required this.repository,
    this.gateway,
    this.demoState = const PackDemoState(),
  });

  final LogRepository repository;

  /// Test seam. Production uses the store gateway.
  final BillingGateway? gateway;

  /// The device's pack demo state, when the caller tracks it
  /// (2026-11-10). While demo mode is on, the page says so up
  /// front: every pack can be previewed free from the Demo
  /// mode section in Settings, and anything bought here is a
  /// real purchase on the real store. Without this, a pack tap
  /// denied by the real rules in demo mode landed on a bare
  /// purchase wall with no hint that a free preview exists.
  final PackDemoState demoState;

  /// Opens the Plus page from a page that holds the settings repository
  /// and the demo state (Care and Profile share this shape).
  static Future<void> open(
    BuildContext context, {
    required LogRepository settings,
    required PackDemoState demoState,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlusPage(repository: settings, demoState: demoState),
      ),
    );
  }

  @override
  State<PlusPage> createState() => _PlusPageState();
}

class _PlusPageState extends State<PlusPage> {
  late final BillingService _billing;
  StreamSubscription<Entitlement>? _sub;
  List<StoreProduct> _products = const [];
  bool _storeAvailable = false;
  bool _loading = true;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _billing = BillingService(
      repository: widget.repository,
      gateway: widget.gateway ?? StoreBillingGateway(),
    );
    _load();
  }

  @override
  void dispose() {
    _sub?.cancel();
    _billing.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    await _billing.start();
    _sub = _billing.changes.listen((_) {
      if (mounted) setState(() {});
    });
    var available = false;
    var products = const <StoreProduct>[];
    try {
      available = await _billing.gateway.isAvailable();
      if (available) {
        products = await _billing.gateway.queryProducts(kStoreProductIds);
      }
    } catch (_) {
      available = false;
    }
    if (!mounted) return;
    setState(() {
      _storeAvailable = available;
      _products = products;
      _loading = false;
    });
  }

  StoreProduct? _product(String id) {
    for (final p in _products) {
      if (p.id == id) return p;
    }
    return null;
  }

  String _priceFor(String id) {
    final product = _product(id);
    if (product != null) return product.priceLabel;
    return id == kPlusYearlyProductId
        ? kPlusYearlyFallbackPrice
        : kLifetimeFallbackPrice;
  }

  Future<void> _buy(String id) async {
    final product = _product(id);
    if (product == null) return;
    setState(() => _notice = null);
    try {
      await _billing.gateway.buy(product);
    } catch (e) {
      if (!mounted) return;
      setState(() => _notice = context.strings.plusPurchaseFailed);
    }
  }

  Future<void> _restore() async {
    setState(() => _notice = context.strings.plusRestoreChecking);
    try {
      await _billing.gateway.restorePurchases();
    } catch (_) {
      if (!mounted) return;
      setState(() => _notice = context.strings.plusRestoreFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = context.strings;
    final entitlement = _billing.entitlement;
    return Scaffold(
      appBar: AppBar(title: Text(s.plusTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(
            entitlement.isPlus
                ? s.plusHeadlineHas(entitlement.labelFor(s.isSpanish))
                : s.plusHeadline,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(s.plusFreeStaysFree),
          if (widget.demoState.enabled) ...[
            const SizedBox(height: AppSpacing.md),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: Text(s.plusDemoBannerBody)),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.plusAddsTitle),
                  const SizedBox(height: AppSpacing.sm),
                  Text(s.plusAddsPacks),
                  Text(s.plusAddsFhir),
                  Text(s.plusAddsReports),
                  Text(s.plusAddsSupport),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (!entitlement.isPlus) ...[
            _PurchaseCard(
              title: s.plusYearlyTitle,
              price: _priceFor(kPlusYearlyProductId),
              subtitle: s.plusYearlySubtitle,
              buyLabel: s.buyPlusAction(s.plusYearlyTitle),
              enabled: _storeAvailable && _product(kPlusYearlyProductId) != null,
              onBuy: () => _buy(kPlusYearlyProductId),
            ),
            const SizedBox(height: AppSpacing.md),
            _PurchaseCard(
              title: s.plusLifetimeTitle,
              price: _priceFor(kLifetimeProductId),
              subtitle: s.plusLifetimeSubtitle,
              buyLabel: s.buyPlusAction(s.plusLifetimeTitle),
              enabled: _storeAvailable && _product(kLifetimeProductId) != null,
              onBuy: () => _buy(kLifetimeProductId),
            ),
          ],
          if (!_loading && !_storeAvailable)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: Text(s.plusStoreUnavailable),
            ),
          if (!_loading &&
              _storeAvailable &&
              _products.isEmpty &&
              !entitlement.isPlus)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: Text(s.plusProductsUnavailable),
            ),
          if (_notice != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: Text(_notice!),
            ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton.icon(
            onPressed: _loading ? null : _restore,
            icon: const Icon(Icons.restore),
            label: Text(s.restorePurchases),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(s.plusRestoreBody),
        ],
      ),
    );
  }
}

class _PurchaseCard extends StatelessWidget {
  const _PurchaseCard({
    required this.title,
    required this.price,
    required this.subtitle,
    required this.buyLabel,
    required this.enabled,
    required this.onBuy,
  });

  final String title;
  final String price;
  final String subtitle;
  final String buyLabel;
  final bool enabled;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(title, style: theme.textTheme.titleMedium),
                ),
                Text(price, style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(subtitle),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: enabled ? onBuy : null,
              child: Text(buyLabel),
            ),
          ],
        ),
      ),
    );
  }
}
