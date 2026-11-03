import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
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
  const PlusPage({super.key, required this.repository, this.gateway});

  final LogRepository repository;

  /// Test seam. Production uses the store gateway.
  final BillingGateway? gateway;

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
      setState(() => _notice = 'The store could not start that purchase.');
    }
  }

  Future<void> _restore() async {
    setState(() => _notice = 'Checking the store for past purchases.');
    try {
      await _billing.gateway.restorePurchases();
    } catch (_) {
      if (!mounted) return;
      setState(() => _notice = 'Restore could not reach the store.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entitlement = _billing.entitlement;
    return Scaffold(
      appBar: AppBar(title: const Text('Zebra Guardian Plus')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(
            entitlement.isPlus
                ? 'You have Plus: ${entitlement.label}. Thank you.'
                : 'One subscription. Every pack, every advanced export.',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'Free stays free: the full tracker with unlimited '
            'history, on-device pattern detection, barcode scanning, '
            'pantry basics, and the basic Doctor Report. Nothing you '
            'can log today is ever paywalled.',
          ),
          const SizedBox(height: AppSpacing.md),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Plus adds:'),
                  SizedBox(height: AppSpacing.sm),
                  Text('- Every condition pack (POTS, MCAS, CVID, EDS, '
                      'mastocytosis, Marfan, Loeys-Dietz, and the ones '
                      'still to come)'),
                  Text('- FHIR R4 export for care teams and portals'),
                  Text('- Research CSV and Data Quality reports'),
                  Text('- Support for the next packs and exports'),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (!entitlement.isPlus) ...[
            _PurchaseCard(
              title: 'Plus, yearly',
              price: _priceFor(kPlusYearlyProductId),
              subtitle: 'Auto-renewing subscription. Cancel any time '
                  'in the store; Plus stays active to the end of the '
                  'paid year.',
              enabled: _storeAvailable && _product(kPlusYearlyProductId) != null,
              onBuy: () => _buy(kPlusYearlyProductId),
            ),
            const SizedBox(height: AppSpacing.md),
            _PurchaseCard(
              title: 'Plus, lifetime',
              price: _priceFor(kLifetimeProductId),
              subtitle: 'One payment, Plus forever on your store '
                  'account. No renewal, nothing to cancel.',
              enabled: _storeAvailable && _product(kLifetimeProductId) != null,
              onBuy: () => _buy(kLifetimeProductId),
            ),
          ],
          if (!_loading && !_storeAvailable)
            const Padding(
              padding: EdgeInsets.only(top: AppSpacing.md),
              child: Text(
                'Purchases are only available in the store version '
                'of Zebra Guardian. This build cannot reach a store, '
                'so buying is disabled here; everything else works.',
              ),
            ),
          if (!_loading &&
              _storeAvailable &&
              _products.isEmpty &&
              !entitlement.isPlus)
            const Padding(
              padding: EdgeInsets.only(top: AppSpacing.md),
              child: Text(
                'The store did not return the Plus products for this '
                'build yet, so buying is disabled until they are '
                'available.',
              ),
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
            label: const Text('Restore Purchases'),
          ),
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'Restore re-checks your store account on a new phone and '
            'turns Plus back on at no charge. Purchases are handled '
            'entirely by Google Play or the App Store; Zebra Guardian '
            'never sees or stores your payment details.',
          ),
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
    required this.enabled,
    required this.onBuy,
  });

  final String title;
  final String price;
  final String subtitle;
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
              child: Text('Buy $title'),
            ),
          ],
        ),
      ),
    );
  }
}
