import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/database/log_repository.dart';
import '../../core/models/product.dart';
import '../../theme.dart';
import 'open_food_facts.dart';
import 'verdict_engine.dart';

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
  });

  final LogRepository repository;
  final String? initialBarcode;

  /// When set (the Pantry scan-to-pantry flow), the result card offers
  /// "Add to pantry" with the scanned product and its verdict, and the
  /// page closes after the add.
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

  @override
  void initState() {
    super.initState();
    _lookup = ProductLookupService(widget.repository);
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
        return;
      }
      final profile = await widget.repository.profile();
      if (!mounted) return;
      setState(() {
        _product = product;
        _verdict = _engine.evaluate(product.label, profile);
        _fromCache = wasCached;
        _phase = _Phase.result;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _phase = _Phase.failed;
      });
    }
  }

  Future<void> _scanAnother() async {
    setState(() {
      _phase = _Phase.scanning;
      _product = null;
      _verdict = null;
      _barcode = null;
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
          'Source: Open Food Facts${_fromCache ? ' (saved on device)' : ''}.',
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Logged as a meal (Snack). Edit it any time in the Log tab.',
        ),
      ),
    );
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
      SnackBar(content: Text('Added to pantry: ${product.displayName}')),
    );
    Navigator.of(context).pop();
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
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved to favorites. Find it on Today.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan a product')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          _cameraCard(context),
          const SizedBox(height: AppSpacing.md),
          _manualEntry(context),
          const SizedBox(height: AppSpacing.lg),
          switch (_phase) {
            _Phase.scanning => const Text(
              'Point the camera at a barcode, or type the number below. '
              'Only the barcode digits leave the device, to look the '
              'product up; results are saved on the device.',
            ),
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
              'We could not find this barcode.',
              'Barcode ${_barcode ?? ''} is not in the product database '
                  'yet. You can still log the food manually in the Log tab.',
            ),
            _Phase.failed => _messageCard(
              context,
              Icons.wifi_off,
              'The lookup did not go through.',
              'You may be offline, and this barcode is not saved on the '
                  'device yet. You can still log the food manually in '
                  'the Log tab.'
                  '${_error == null ? '' : '\n\nDetail: $_error'}',
            ),
          },
        ],
      ),
    );
  }

  Widget _cameraCard(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 260,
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
                          'Camera permission is off. Turn it on in '
                              'Settings, Apps, Zebra Guardian, Permissions, '
                              'Camera, then Allow. Or type the barcode '
                              'number below.',
                        MobileScannerErrorCode.unsupported =>
                          'This device reports no usable camera. '
                              'Type the barcode number below instead.',
                        _ =>
                          'The camera hit a problem '
                              '(${error.errorCode.name}). Type the barcode '
                              'number below, or leave and reopen this tab.',
                      },
                      textAlign: TextAlign.center,
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  ),
                ),
              ),
            ),
            IgnorePointer(
              child: Center(
                child: Container(
                  width: 230,
                  height: 150,
                  decoration: BoxDecoration(
                    border: Border.all(color: scheme.primary, width: 3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            Positioned(
              right: AppSpacing.sm,
              top: AppSpacing.sm,
              child: IconButton.filledTonal(
                icon: const Icon(Icons.flashlight_on_outlined),
                tooltip: 'Torch',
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

  Widget _manualEntry(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _manualController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Barcode number',
              hintText: 'e.g. 3017620422003',
            ),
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
          child: const Text('Look up'),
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
              child: const Text('Try another barcode'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resultCard(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final product = _product!;
    final verdict = _verdict!;
    final (verdictColor, verdictIcon) = switch (verdict.level) {
      VerdictLevel.contains => (scheme.error, Icons.block),
      VerdictLevel.caution => (context.tokens.caution, Icons.warning_amber),
      VerdictLevel.noListedFound => (scheme.primary, Icons.check_circle),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: verdictColor.withValues(alpha: 0.12),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(verdictIcon, color: verdictColor, size: 28),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        verdict.headline,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: verdictColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(product.displayName, style: theme.textTheme.titleMedium),
                Text('Barcode ${product.barcode}'),
                for (final match in verdict.matches)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(
                      match.matchedTerms.isEmpty
                          ? '${match.allergenLabel}: listed on the label data '
                                '(${match.source}).'
                          : '${match.allergenLabel}: found in the ingredients '
                                '(${match.matchedTerms.join(', ')}).',
                    ),
                  ),
                for (final caution in verdict.cautions)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(caution),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ingredients', style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                if (product.label.ingredientsText.isEmpty)
                  const Text('No ingredient list in the data source.')
                else
                  _highlightedIngredients(
                    context,
                    product.label.ingredientsText,
                    _engine.matchedTerms(verdict),
                  ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Source: Open Food Facts'
                  '${_fromCache ? ' (saved on this device)' : ''}.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  VerdictEngine.disclaimer,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (widget.onAddToPantry != null) ...[
          FilledButton.icon(
            onPressed: _addToPantry,
            icon: const Icon(Icons.kitchen_outlined),
            label: const Text('Add to pantry'),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        FilledButton.icon(
          onPressed: _logAsMeal,
          icon: const Icon(Icons.restaurant),
          label: const Text('Log as meal'),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          onPressed: _saveFavorite,
          icon: const Icon(Icons.star_outline),
          label: const Text('Save to favorites'),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextButton.icon(
          onPressed: _scanAnother,
          icon: const Icon(Icons.qr_code_scanner),
          label: const Text('Scan another'),
        ),
      ],
    );
  }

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
