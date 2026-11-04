import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/a11y.dart';
import '../../core/database/log_repository.dart';
import '../../core/models/product.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../voice/voice_text_field.dart';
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
      final verdict = _engine.evaluate(product.label, profile);
      setState(() {
        _product = product;
        _verdict = verdict;
        _fromCache = wasCached;
        _phase = _Phase.result;
      });
      // The verdict is the whole point of the scan: speak it, so a
      // low-vision user hears it without hunting for the card.
      announceForScreenReader(
        context,
        _localizedHeadline(context.strings, verdict),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _phase = _Phase.failed;
      });
    }
  }

  /// The verdict headline in the app language. The engine's own
  /// headline stays canonical English and is what gets written into
  /// stored meal notes; the screen and the screen reader speak the
  /// patient's language. Level and wording rules are the engine's:
  /// missing data is Caution here too, never the clean verdict.
  String _localizedHeadline(AppStrings s, Verdict verdict) {
    switch (verdict.level) {
      case VerdictLevel.contains:
        return s.verdictContains(
          verdict.matches.map((m) => m.allergenLabel).join(', '),
        );
      case VerdictLevel.caution:
        return s.verdictCaution;
      case VerdictLevel.noListedFound:
        return s.verdictNoneFound;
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
      SnackBar(content: Text(context.strings.loggedAsMealSnack)),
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
      SnackBar(
        content: Text(context.strings.addedToPantry(product.displayName)),
      ),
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
      SnackBar(content: Text(context.strings.savedToFavorites)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Scaffold(
      appBar: AppBar(title: Text(s.scanTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          _cameraCard(context),
          const SizedBox(height: AppSpacing.md),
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
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 48),
              ),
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
    // card. Contains is terracotta with white text; Caution is
    // mustard and no-listed is sage, both with dark ink text so the
    // words stay readable. The engine's levels and wording are
    // unchanged; missing data still lands on Caution, never here on
    // the sage card.
    final verdictBackground = switch (verdict.level) {
      VerdictLevel.contains => context.tokens.terracotta,
      VerdictLevel.caution => context.tokens.mustard,
      VerdictLevel.noListedFound => context.tokens.sage,
    };
    final verdictForeground = verdict.level == VerdictLevel.contains
        ? Colors.white
        : context.tokens.ink;
    final verdictIcon = switch (verdict.level) {
      VerdictLevel.contains => Icons.block,
      VerdictLevel.caution => Icons.warning_amber,
      VerdictLevel.noListedFound => Icons.check_circle,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // What was scanned (the design's product card).
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.displayName, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  context.strings.isSpanish
                      ? 'Código de barras ${product.barcode}'
                      : 'Barcode ${product.barcode}',
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  context.strings.isSpanish
                      ? 'Fuente: Open Food Facts'
                          '${_fromCache ? ' (guardado en este dispositivo)' : ''}.'
                      : 'Source: Open Food Facts'
                          '${_fromCache ? ' (saved on this device)' : ''}.',
                  style: theme.textTheme.bodySmall,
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
                          _localizedHeadline(context.strings, verdict),
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: verdictForeground,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                for (final match in verdict.matches)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(
                      match.matchedTerms.isEmpty
                          ? '${match.allergenLabel}: listed on the label data '
                                '(${match.source}).'
                          : '${match.allergenLabel}: found in the ingredients '
                                '(${match.matchedTerms.join(', ')}).',
                      style: TextStyle(color: verdictForeground),
                    ),
                  ),
                for (final caution in verdict.cautions)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(
                      caution,
                      style: TextStyle(color: verdictForeground),
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  VerdictEngine.disclaimer,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: verdictForeground,
                  ),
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
        // The design's action row in the scan-to-pantry flow; the
        // plain scanner keeps Log as meal as its primary action.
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
                    foregroundColor: Colors.white,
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
          FilledButton.icon(
            onPressed: _logAsMeal,
            icon: const Icon(Icons.restaurant),
            label: Text(context.strings.logAsMeal),
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 48),
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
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
