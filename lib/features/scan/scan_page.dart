import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/a11y.dart';
import '../../core/database/log_repository.dart';
import '../../core/models/allergy_profile.dart';
import '../../core/models/product.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../../theme/zara_alive.dart';
import '../../theme/zara_mirror.dart';
import '../voice/voice_text_field.dart';
import 'open_food_facts.dart';
import 'trusted_product.dart';
import 'verdict_engine.dart';
import 'verdict_provenance.dart';

/// Scan: point the camera at a barcode (or type it), look the product
/// up, and get a label-information verdict against the user's allergy
/// profile. The verdict reports what the label data says; it is never
/// a safety judgment, and the disclaimer says so on every result.
class ScanPage extends StatefulWidget {
  const ScanPage({
    super.key,
    required this.repository,
    this.initialBarcode,
    this.onAddToPantry,
    this.lookupService,
  });

  final LogRepository repository;
  final String? initialBarcode;

  /// Test seam: an injected lookup service (mock HTTP client,
  /// Brave key) so widget tests can drive the real lookup paths —
  /// including the Brave backup — instead of only the cache.
  /// Production leaves this null and the page builds its own.
  final ProductLookupService? lookupService;

  /// When set (the Pantry scan-to-pantry flow), the result card's
  /// "Add to pantry" runs this callback with the scanned product and
  /// its verdict, and the page closes after the add. When null (the
  /// plain scanner), the same action adds through the repository
  /// directly and the page stays on the result.
  final Future<void> Function(CachedProduct product, Verdict verdict)?
  onAddToPantry;

  @override
  State<ScanPage> createState() => _ScanPageState();
}

enum _Phase { scanning, loading, result, notFound, failed }

class _ScanPageState extends State<ScanPage> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  final TextEditingController _manualController = TextEditingController();
  late final ProductLookupService _lookup;
  final VerdictEngine _engine = const VerdictEngine();

  _Phase _phase = _Phase.scanning;
  String? _barcode;
  CachedProduct? _product;
  Verdict? _verdict;
  bool _fromCache = false;
  String? _error;

  /// The profile the current verdict was computed against, kept so
  /// the provenance facts and any refresh recompute use exactly the
  /// same inputs.
  AllergyProfile? _profile;

  /// A manual or background data refresh is in flight.
  bool _refreshing = false;

  /// The user's stored trust for the scanned barcode, if any
  /// (my-safe-foods). Shown alongside the verdict, never instead of
  /// it; staleness is computed from the label fingerprint.
  TrustedProduct? _trusted;

  /// Whether the scanned barcode is already in the pantry, checked
  /// when the result loads and flipped when the user adds it from
  /// here, so the Add to pantry action shows its state.
  bool _inPantry = false;

  @override
  void initState() {
    super.initState();
    _lookup = widget.lookupService ?? ProductLookupService(widget.repository);
    final initial = widget.initialBarcode;
    if (initial != null && initial.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _runLookup(initial));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _manualController.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_phase != _Phase.scanning) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw != null && raw.isNotEmpty) {
        _runLookup(raw);
        return;
      }
    }
  }

  Future<void> _runLookup(String barcode) async {
    setState(() {
      _phase = _Phase.loading;
      _barcode = barcode;
      _error = null;
    });
    try {
      await _controller.stop();
    } catch (_) {
      // Camera may be unavailable (emulator); the lookup still runs.
    }
    final wasCached = await widget.repository.cachedProduct(barcode) != null;
    try {
      final product = await _lookup.lookup(barcode);
      if (!mounted) return;
      if (product == null) {
        setState(() => _phase = _Phase.notFound);
        // The outcome card is plain text with no live region: say
        // it, so a screen-reader user who waited on the spinner
        // hears the result (accessibility pass 2026-11-09).
        announceForScreenReader(context, context.strings.scanNotFoundTitle);
        return;
      }
      final profile = await widget.repository.profile();
      final trusted = await widget.repository.trustedProduct(barcode);
      final inPantry = await widget.repository.pantryContainsBarcode(barcode);
      if (!mounted) return;
      final verdict = _engine.evaluate(product.label, profile);
      setState(() {
        _product = product;
        _verdict = verdict;
        _trusted = trusted;
        _profile = profile;
        _fromCache = wasCached;
        _inPantry = inPantry;
        _phase = _Phase.result;
      });
      if (wasCached) {
        // The cache answered instantly; now check the source for
        // newer label data in the background (v17 cache finish).
        // If the data changed, the verdict and the trust state are
        // recomputed from it, which is also what makes a trusted
        // product able to go stale while the user is looking at it.
        unawaited(_refreshData(silent: true));
      }
      // The verdict is the whole point of the scan: speak it, so a
      // low-vision user hears it without hunting for the card.
      announceForScreenReader(
        context,
        localizedVerdictHeadline(context.strings, verdict),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _phase = _Phase.failed;
      });
      announceForScreenReader(context, context.strings.scanFailedTitle);
    }
  }

  /// Refreshes the label data for the current barcode from the
  /// source, bypassing the cache, and recomputes the verdict and
  /// trust state from whatever comes back. Silent mode (the
  /// automatic background refresh after a cache hit) never interrupts
  /// the user: failures keep the data already on screen, and the
  /// screen updates only when fresh data actually arrived.
  Future<void> _refreshData({required bool silent}) async {
    final barcode = _barcode;
    final profile = _profile;
    if (barcode == null || profile == null || _refreshing) return;
    setState(() => _refreshing = true);
    try {
      final fresh = await _lookup.refresh(barcode);
      if (!mounted || _barcode != barcode || _phase != _Phase.result) {
        return;
      }
      if (fresh == null) {
        if (!silent) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.strings.scanNotFoundBody(barcode))),
          );
        }
        return;
      }
      final trusted = await widget.repository.trustedProduct(barcode);
      if (!mounted || _barcode != barcode) return;
      // Remember what was on screen: if the fresh data changes the
      // verdict or makes a trust go stale, that change is spoken,
      // not just repainted (accessibility pass 2026-11-09). The
      // live region covers the headline text only; trust state and
      // changed detail lines sit outside it.
      final previousHeadline = _verdict == null
          ? null
          : localizedVerdictHeadline(context.strings, _verdict!);
      final wasStale =
          _trusted != null &&
          _product != null &&
          trustStateFor(_trusted, _product!.label) == TrustState.stale;
      final newVerdict = _engine.evaluate(fresh.label, profile);
      setState(() {
        _product = fresh;
        _verdict = newVerdict;
        _trusted = trusted;
        _fromCache = false;
      });
      final newHeadline = localizedVerdictHeadline(context.strings, newVerdict);
      if (newHeadline != previousHeadline) {
        announceForScreenReader(context, newHeadline);
      }
      final isStale =
          trusted != null &&
          trustStateFor(trusted, fresh.label) == TrustState.stale;
      if (isStale && !wasStale) {
        announceForScreenReader(context, context.strings.trustStaleTitle);
      }
      if (!silent) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.strings.dataRefreshedSnack)),
        );
      }
    } catch (_) {
      // A failed refresh never takes the current result away.
      if (!silent && mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.strings.scanFailedBody)));
      }
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  Future<void> _scanAnother() async {
    setState(() {
      _phase = _Phase.scanning;
      _product = null;
      _verdict = null;
      _trusted = null;
      _profile = null;
      _barcode = null;
      _inPantry = false;
    });
    try {
      await _controller.start();
    } catch (_) {
      // Manual entry remains available below the camera view.
    }
  }

  Future<void> _logAsMeal() async {
    final product = _product;
    final verdict = _verdict;
    if (product == null || verdict == null) return;
    final hasGlutenHit = verdict.matches.any(
      (m) => m.allergenLabel == 'Gluten' || m.allergenLabel == 'Wheat',
    );
    await widget.repository.logMeal(
      mealType: 'Snack',
      foods: [product.displayName],
      glutenFree: !hasGlutenHit,
      ateOut: false,
      notes:
          'Scanned barcode ${product.barcode}. '
          'Label check: ${verdict.headline}. '
          '${product.isBraveBackup
              ? 'Source: Brave web search (name only — check the physical label).'
              : 'Source: Open Food Facts${_fromCache ? ' (saved on device)' : ''}.'}',
    );
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.strings.loggedAsMealSnack)));
    Navigator.of(context).pop();
  }

  Future<void> _addToPantry() async {
    final product = _product;
    final verdict = _verdict;
    final callback = widget.onAddToPantry;
    if (product == null || verdict == null || callback == null) return;
    await callback(product, verdict);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.strings.addedToPantry(product.displayName)),
      ),
    );
    Navigator.of(context).pop();
  }

  /// Adds the scanned product to the pantry from the plain scanner
  /// (no pantry-flow callback): the same repository call the
  /// scan-to-pantry flow makes. The item stores the product name
  /// and barcode; its verdict is read back from the cached label
  /// data by barcode, exactly as the pantry list shows it. Unlike
  /// the pantry flow the page stays open, so the user can still
  /// log the meal or trust the product afterwards.
  Future<void> _addToPantryFromResult() async {
    final product = _product;
    if (product == null || _inPantry) return;
    await widget.repository.addPantryItem(
      name: product.displayName,
      barcode: product.barcode,
    );
    if (!mounted) return;
    setState(() => _inPantry = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.strings.addedToPantry(product.displayName)),
      ),
    );
  }

  /// The Add to pantry button for the plain scanner: an action
  /// until the product is in, then a disabled state marker.
  Widget _pantryActionButton(BuildContext context) {
    if (_inPantry) {
      return FilledButton.icon(
        onPressed: null,
        icon: const Icon(Icons.check),
        label: Text(context.strings.inPantryLabel),
        style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
      );
    }
    return FilledButton.icon(
      onPressed: _addToPantryFromResult,
      icon: const Icon(Icons.kitchen_outlined),
      label: Text(context.strings.addToPantry),
      style: FilledButton.styleFrom(
        backgroundColor: context.tokens.sage,
        foregroundColor: context.tokens.onSage,
        minimumSize: const Size(0, 48),
      ),
    );
  }

  /// Marks the scanned product as trusted by the user, bound to the
  /// label data behind the current (Caution) verdict.
  Future<void> _trust() async {
    final product = _product;
    final verdict = _verdict;
    if (product == null || verdict == null) return;
    final trusted = await widget.repository.trustProduct(
      product: product,
      verdictLevel: verdict.level.name,
    );
    if (!mounted) return;
    setState(() => _trusted = trusted);
    // The trust block repaints in place and the button that had
    // focus is replaced: speak the outcome (2026-11-09).
    announceForScreenReader(context, context.strings.trustAddedAnnounce);
  }

  Future<void> _removeTrust() async {
    final product = _product;
    if (product == null) return;
    await widget.repository.untrustProduct(product.barcode);
    if (!mounted) return;
    setState(() => _trusted = null);
    announceForScreenReader(context, context.strings.trustRemovedAnnounce);
  }

  /// Spanish display for a catalog allergen label. The engine's
  /// labels are canonical English display data; the shared map in
  /// allergy_profile.dart covers the catalog (and plural forms),
  /// and anything else (custom allergens, in the patient's own
  /// words) displays as stored.
  String _allergenDisplay(AppStrings s, String label) =>
      s.isSpanish ? spanishAllergenLabel(label) : label;

  /// A caution line in the app language. The engine's cautions are
  /// canonical English (they are also what older stored data used);
  /// the three shapes it produces are re-rendered from the string
  /// table in Spanish mode.
  String _localizedCaution(AppStrings s, String caution) {
    if (!s.isSpanish) return caution;
    if (caution == 'The data source lists no ingredients for this product.') {
      return s.cautionNoIngredients;
    }
    if (caution == 'The data source gives no allergen declaration.') {
      return s.cautionNoDeclaration;
    }
    final traces = RegExp(
      r'^The label data lists possible traces of (.+)\.$',
    ).firstMatch(caution);
    if (traces != null) {
      final lower = traces.group(1)!;
      final label = allergenLabelsEs.keys.firstWhere(
        (k) => k.toLowerCase() == lower,
        orElse: () => lower,
      );
      return s.cautionTraces(_allergenDisplay(s, label).toLowerCase());
    }
    return caution;
  }

  Future<void> _saveFavorite() async {
    final product = _product;
    if (product == null) return;
    await widget.repository.addFavorite(
      kind: 'product',
      label: product.displayName,
      payload: {'barcode': product.barcode, 'name': product.displayName},
    );
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.strings.savedToFavorites)));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Scaffold(
      appBar: AppBar(title: Text(s.scanTitle)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          pageBottomInset(context, AppSpacing.lg),
        ),
        children: [
          // In the result phase the camera card goes away: the
          // verdict is the point of the scan and must be visible
          // without scrolling (field report 2026-11-07). Scan
          // another brings the camera back.
          if (_phase != _Phase.result) ...[
            _cameraCard(context),
            const SizedBox(height: AppSpacing.md),
          ],
          _manualEntry(context),
          const SizedBox(height: AppSpacing.lg),
          switch (_phase) {
            _Phase.scanning => Text(s.scanInstructions),
            _Phase.loading => const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: CircularProgressIndicator(),
              ),
            ),
            _Phase.result => _resultCard(context),
            _Phase.notFound => _messageCard(
              context,
              Icons.search_off,
              s.scanNotFoundTitle,
              s.scanNotFoundBody(_barcode ?? ''),
            ),
            _Phase.failed => _messageCard(
              context,
              Icons.wifi_off,
              s.scanFailedTitle,
              '${s.scanFailedBody}'
              '${_error == null ? '' : '\n\nDetail: $_error'}',
            ),
          },
        ],
      ),
    );
  }

  Widget _cameraCard(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = context.strings;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 300,
        child: Stack(
          fit: StackFit.expand,
          children: [
            MobileScanner(
              controller: _controller,
              onDetect: _onDetect,
              errorBuilder: (context, error) => ColoredBox(
                color: scheme.surfaceContainerHighest,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Text(
                      switch (error.errorCode) {
                        MobileScannerErrorCode.permissionDenied =>
                          s.cameraPermissionOff,
                        MobileScannerErrorCode.unsupported =>
                          s.cameraUnsupported,
                        _ => s.cameraProblem(error.errorCode.name),
                      },
                      textAlign: TextAlign.center,
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  ),
                ),
              ),
            ),
            // Viewfinder framing from the FigCraft design: white
            // corner brackets, a terracotta scan line, and a short
            // instruction chip, over the live camera feed.
            IgnorePointer(
              child: Stack(
                children: [
                  Positioned(
                    left: 28,
                    top: 36,
                    child: _viewfinderCorner(top: true, left: true),
                  ),
                  Positioned(
                    right: 28,
                    top: 36,
                    child: _viewfinderCorner(top: true, left: false),
                  ),
                  Positioned(
                    left: 28,
                    bottom: 36,
                    child: _viewfinderCorner(top: false, left: true),
                  ),
                  Positioned(
                    right: 28,
                    bottom: 36,
                    child: _viewfinderCorner(top: false, left: false),
                  ),
                  Positioned(
                    left: 28,
                    right: 28,
                    top: 148,
                    child: Container(
                      height: 3,
                      color: context.tokens.terracotta,
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 104,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          context.strings.barcodeInFrame,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: AppSpacing.sm,
              top: AppSpacing.sm,
              child: IconButton.filledTonal(
                icon: const Icon(Icons.flashlight_on_outlined),
                tooltip: context.strings.torch,
                onPressed: () async {
                  try {
                    await _controller.toggleTorch();
                  } catch (_) {
                    // No torch on this device; nothing to do.
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _viewfinderCorner({required bool top, required bool left}) {
    const side = BorderSide(color: Colors.white, width: 4);
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        border: Border(
          top: top ? side : BorderSide.none,
          bottom: top ? BorderSide.none : side,
          left: left ? side : BorderSide.none,
          right: left ? BorderSide.none : side,
        ),
      ),
    );
  }

  Widget _manualEntry(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: VoiceTextField(
            controller: _manualController,
            keyboardType: TextInputType.number,
            labelText: context.strings.barcodeNumber,
            hintText: 'e.g. 3017620422003',
            onSubmitted: (value) {
              final v = value.trim();
              if (v.isNotEmpty) _runLookup(v);
            },
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        FilledButton(
          onPressed: () {
            final v = _manualController.text.trim();
            if (v.isNotEmpty) _runLookup(v);
          },
          style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
          child: Text(context.strings.lookUp),
        ),
      ],
    );
  }

  Widget _messageCard(
    BuildContext context,
    IconData icon,
    String title,
    String body,
  ) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 32, color: theme.colorScheme.primary),
            const SizedBox(height: AppSpacing.sm),
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(body),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton(
              onPressed: _scanAnother,
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
              child: Text(context.strings.tryAnother),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resultCard(BuildContext context) {
    final theme = Theme.of(context);
    final product = _product!;
    final verdict = _verdict!;
    // Verdict styling from the FigCraft design: one solid accent
    // card. Contains is terracotta, Caution is mustard and
    // no-listed is sage. The foreground is the token paired with
    // each surface for AA text contrast (onTerracotta, ink on
    // mustard, onSage): every line on the card, headline, matches,
    // cautions and disclaimer alike, clears 4.5:1 in all six theme
    // and brightness combinations (test/theme_contrast_test.dart).
    // The engine's levels and wording are unchanged; missing data
    // still lands on Caution, never here on the sage card.
    final verdictBackground = switch (verdict.level) {
      VerdictLevel.contains => context.tokens.terracotta,
      VerdictLevel.caution => context.tokens.mustard,
      VerdictLevel.noListedFound => context.tokens.sage,
    };
    final verdictForeground = switch (verdict.level) {
      VerdictLevel.contains => context.tokens.onTerracotta,
      VerdictLevel.caution => context.tokens.ink,
      VerdictLevel.noListedFound => context.tokens.onSage,
    };
    final verdictIcon = switch (verdict.level) {
      VerdictLevel.contains => Icons.block,
      VerdictLevel.caution => Icons.warning_amber,
      VerdictLevel.noListedFound => Icons.check_circle,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // What was scanned (the design's product card). Compact:
        // it now sits directly above the verdict in the first
        // screenful, so it gives back its padding to the verdict.
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.displayName, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                // Barcode on one line (UI assessment, 2026-12-06):
                // the digits must never split mid-number. The line
                // scales down instead of wrapping when large text
                // leaves no room.
                SizedBox(
                  width: double.infinity,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      context.strings.barcodeLine(product.barcode),
                      softWrap: false,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  // A Brave backup is a web-search name guess, not
                  // label data: say so, instead of the Open Food
                  // Facts source line. This is provenance, not
                  // metadata, so it reads at body size (UI
                  // assessment, 2026-12-06) — the age line below
                  // stays small.
                  product.isBraveBackup
                      ? context.strings.sourceBraveLine
                      : context.strings.sourceLine(_fromCache),
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                // A Wrap, not a Row (accessibility pass
                // 2026-11-09): at 200 percent text the refresh
                // button's label no longer fits beside the age
                // line, crushed the line to zero width and
                // overflowed the row. Same content; the button
                // drops below the line when space runs out.
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      dataAgeText(
                        context.strings,
                        DateTime.now().difference(product.fetchedAt),
                      ),
                      style: theme.textTheme.bodySmall,
                    ),
                    if (_refreshing)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      TextButton.icon(
                        onPressed: () => _refreshData(silent: false),
                        icon: const Icon(Icons.refresh, size: 18),
                        label: Text(context.strings.refreshDataAction),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(0, 48),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          color: verdictBackground,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(verdictIcon, color: verdictForeground, size: 28),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          localizedVerdictHeadline(context.strings, verdict),
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: verdictForeground,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    // Zara reacts to the verdict: a small hop for the
                    // clean result, a careful head tilt for caution
                    // and for contains alike (she never celebrates a
                    // contains). The headline text stays the verdict
                    // of record; she is a companion, not the signal.
                    ZaraAlive(
                      size: 56,
                      mood: verdict.level == VerdictLevel.noListedFound
                          ? ZaraMood.celebrate
                          : ZaraMood.caution,
                    ),
                  ],
                ),
                // Source strength, on the card itself (product/UX
                // audit, 2026-12-04): a Brave backup verdict rests
                // on a web-search NAME only — no label data — and
                // until now the only sign was the small source line
                // on the product card above. A tired user in an
                // aisle reads the big card, not the small print, so
                // the weakest-evidence verdict in the app now
                // carries its own banner, in the theme's base
                // paper/ink pair, inside the verdict card.
                if (product.isBraveBackup) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: context.tokens.paper,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: verdictForeground),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.travel_explore,
                          size: 20,
                          color: context.tokens.ink,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            context.strings.verdictNameOnlyBanner,
                            style: TextStyle(
                              color: context.tokens.ink,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                for (final match in verdict.matches)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(
                      match.matchedTerms.isEmpty
                          ? context.strings.matchListedLine(
                              _allergenDisplay(
                                context.strings,
                                match.allergenLabel,
                              ),
                              match.source == 'allergens list'
                                  ? context.strings.sourceAllergensList
                                  : context.strings.sourceIngredients,
                            )
                          : context.strings.matchFoundLine(
                              _allergenDisplay(
                                context.strings,
                                match.allergenLabel,
                              ),
                              match.matchedTerms.join(', '),
                            ),
                      style: TextStyle(color: verdictForeground),
                    ),
                  ),
                for (final caution in verdict.cautions)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(
                      _localizedCaution(context.strings, caution),
                      style: TextStyle(color: verdictForeground),
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  context.strings.verdictDisclaimer,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: verdictForeground,
                  ),
                ),
              ],
            ),
          ),
        ),
        ..._trustSection(context),
        const SizedBox(height: AppSpacing.md),
        // Actions sit with the verdict, not below the ingredients:
        // Add to pantry alongside the trust action above it (field
        // report 2026-11-07). The pantry flow keeps its sage add
        // button (it closes the page after the add); the plain
        // scanner adds in place and flips to an In pantry state.
        if (widget.onAddToPantry != null)
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _addToPantry,
                  icon: const Icon(Icons.kitchen_outlined),
                  label: Text(context.strings.addToPantry),
                  style: FilledButton.styleFrom(
                    backgroundColor: context.tokens.sage,
                    foregroundColor: context.tokens.onSage,
                    minimumSize: const Size(0, 48),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _logAsMeal,
                  icon: const Icon(Icons.restaurant),
                  label: Text(context.strings.logAsMeal),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                ),
              ),
            ],
          )
        else
          Row(
            children: [
              Expanded(child: _pantryActionButton(context)),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _logAsMeal,
                  icon: const Icon(Icons.restaurant),
                  label: Text(context.strings.logAsMeal),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                ),
              ),
            ],
          ),
        const SizedBox(height: AppSpacing.md),
        // Why this verdict (v17 change set 4): the shown work behind
        // the verdict card, one plain fact per line, computed from
        // the same inputs the engine used.
        if (_profile != null)
          Card(
            child: ExpansionTile(
              title: Text(
                context.strings.whyThisVerdict,
                style: theme.textTheme.titleMedium,
              ),
              childrenPadding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              children: [
                ...provenanceFactRows(
                  context.strings,
                  verdict: verdict,
                  label: product.label,
                  profile: _profile!,
                  fetchedAt: product.fetchedAt,
                  rowPadding: const EdgeInsets.only(top: AppSpacing.xs),
                  allergenDisplay: (label) =>
                      _allergenDisplay(context.strings, label),
                ),
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.strings.ingredients,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                if (product.label.ingredientsText.isEmpty)
                  Text(context.strings.noIngredients)
                else
                  _highlightedIngredients(
                    context,
                    product.label.ingredientsText,
                    _engine.matchedTerms(verdict),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton.icon(
          onPressed: _saveFavorite,
          icon: const Icon(Icons.star_outline),
          label: Text(context.strings.saveToFavorites),
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextButton.icon(
          onPressed: _scanAnother,
          icon: const Icon(Icons.qr_code_scanner),
          label: Text(context.strings.scanAnother),
          style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
        ),
      ],
    );
  }

  /// The my-safe-foods trust block (v16 change set 2), sitting
  /// between the verdict card and the ingredients: an offer to trust
  /// when the verdict is Caution and no trust exists, a "Trusted by
  /// you" state when the trust is current, and a stale warning with
  /// re-confirm / remove when the label data changed. The app
  /// verdict above always stands on its own; this never replaces it.
  List<Widget> _trustSection(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    final product = _product!;
    final verdict = _verdict!;
    final state = trustStateFor(_trusted, product.label);
    if (state == TrustState.none && verdict.level != VerdictLevel.caution) {
      return const [];
    }
    return [
      const SizedBox(height: AppSpacing.md),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (state == TrustState.current) ...[
                Row(
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        s.trustedByYou,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  s.trustedOn(_formatDate(_trusted!.markedAt)),
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                TextButton.icon(
                  onPressed: _removeTrust,
                  icon: const Icon(Icons.remove_circle_outline),
                  label: Text(s.removeTrustAction),
                  style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
                ),
              ] else if (state == TrustState.stale) ...[
                Row(
                  children: [
                    Icon(Icons.update_outlined, color: context.tokens.caution),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        s.trustStaleTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(s.trustStaleBody),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    if (verdict.level == VerdictLevel.caution)
                      FilledButton.tonalIcon(
                        onPressed: _trust,
                        icon: const Icon(Icons.verified_user_outlined),
                        label: Text(s.trustAgainAction),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 48),
                        ),
                      ),
                    TextButton.icon(
                      onPressed: _removeTrust,
                      icon: const Icon(Icons.remove_circle_outline),
                      label: Text(s.removeTrustAction),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 48),
                      ),
                    ),
                  ],
                ),
              ] else ...[
                // Caution from missing or insufficient data, and the
                // user has not trusted this barcode: offer the mark.
                FilledButton.tonalIcon(
                  onPressed: _trust,
                  icon: const Icon(Icons.verified_user_outlined),
                  label: Text(s.trustThisProduct),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                ),
              ],
            ],
          ),
        ),
      ),
    ];
  }

  static String _formatDate(DateTime t) =>
      '${t.year}-${t.month.toString().padLeft(2, '0')}-'
      '${t.day.toString().padLeft(2, '0')}';

  Widget _highlightedIngredients(
    BuildContext context,
    String text,
    List<String> terms,
  ) {
    final theme = Theme.of(context);
    if (terms.isEmpty) return Text(text);
    final pattern = RegExp(
      terms.map((t) => r'\b' + RegExp.escape(t) + r'\b').join('|'),
      caseSensitive: false,
    );
    final spans = <TextSpan>[];
    var last = 0;
    for (final match in pattern.allMatches(text)) {
      if (match.start > last) {
        spans.add(TextSpan(text: text.substring(last, match.start)));
      }
      spans.add(
        TextSpan(
          text: text.substring(match.start, match.end),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.error,
          ),
        ),
      );
      last = match.end;
    }
    if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
    return Text.rich(TextSpan(children: spans));
  }
}
