import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/database/log_repository.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../scan/open_food_facts.dart';
import 'barcode_merge.dart';
import 'barcode_photo.dart';
import 'pantry_photo.dart';
import 'photo_capture.dart';
import 'photo_text.dart';
import 'receipt_text.dart';

/// Pantry capture (v46/v47): photo/gallery/camera/video-frames of a
/// shelf, labels, or receipt. OCR is on-device ML Kit; nothing is
/// uploaded. Every extracted item is reviewed/edited/removed
/// before Save all. Receipt lines keep UPC/qty/price and merge
/// duplicates; payment lines are dropped by the parser.
class ImportPantryPhotoPage extends StatefulWidget {
  const ImportPantryPhotoPage({super.key, required this.repository});
  final LogRepository repository;
  @override
  State<ImportPantryPhotoPage> createState() => _ImportPantryPhotoPageState();
}

class _Row {
  _Row(this.item)
    : name = TextEditingController(text: item.name),
      qty = TextEditingController(
        text: item.quantity % 1 == 0
            ? item.quantity.toInt().toString()
            : item.quantity.toString(),
      );
  final PantryCaptureItem item;
  final TextEditingController name;
  final TextEditingController qty;
}

class _ImportPantryPhotoPageState extends State<ImportPantryPhotoPage> {
  List<_Row>? _rows;
  ReceiptSummary? _summary;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    for (final r in _rows ?? const <_Row>[]) {
      r.name.dispose();
      r.qty.dispose();
    }
    super.dispose();
  }

  Future<void> _processImages(List<(Uint8List, String)> images) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final allLines = <String>[];
      for (final (bytes, ext) in images) {
        allLines.addAll(await recognizePhotoLinesTiled(bytes, extension: ext));
      }
      // v47: decode EVERY barcode in the photo(s)/frames on-device.
      List<String> codes = const [];
      try {
        codes = await decodeBarcodesInPhotos(images);
      } catch (_) {
        codes = const []; // OCR path still works without barcodes.
      }
      if (!mounted) return;
      if (allLines.isEmpty && codes.isEmpty) {
        setState(() {
          _busy = false;
          _error = context.strings.photoNoTextFound;
        });
        return;
      }
      // Receipt-shaped input: priced lines win, with UPC/dupes.
      final receipt = parseReceiptLines(allLines);
      var items = receipt.length >= 3
          ? receipt
                .map(
                  (r) => PantryCaptureItem(
                    name: r.name,
                    quantity: r.quantity,
                    upc: r.upc,
                    allergenHints: r.allergenHints,
                  ),
                )
                .toList()
          : extractPantryItems(allLines);
      items = mergeBarcodesIntoItems(items, codes);
      // Enrich unmatched barcode rows via Open Food Facts (digits
      // only, privacy-ledger path in the service). A miss/failure
      // leaves the needs-check row; never block review.
      final lookup = ProductLookupService(widget.repository);
      for (var i = 0; i < items.length; i++) {
        final item = items[i];
        if (item.upc == null || !item.name.startsWith('Barcode ')) continue;
        try {
          final product = await lookup.lookup(item.upc!);
          if (product == null || product.name.trim().isEmpty) continue;
          final display = product.brands.trim().isEmpty
              ? product.name.trim()
              : '${product.brands.trim()} ${product.name.trim()}';
          items[i] = PantryCaptureItem(
            name: display,
            quantity: item.quantity,
            expiryDate: item.expiryDate,
            upc: item.upc,
            allergenHints: product.label.allergenKeys.toList(),
            glutenRisk: product.label.allergenKeys.contains('gluten'),
            confidence: 0.9,
          );
        } catch (_) {
          // Keep the Barcode row for manual naming.
        }
      }
      if (!mounted) return;
      setState(() {
        _busy = false;
        _summary = parseReceiptSummary(allLines);
        _rows = items.map(_Row.new).toList();
        if (_rows!.isEmpty) _error = context.strings.photoNoTextFound;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = context.strings.photoReadError('$e');
      });
    }
  }

  Future<void> _pickPhotos() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: true,
      withData: true,
    );
    if (result == null) return;
    final images = <(Uint8List, String)>[
      for (final f in result.files)
        if (f.bytes != null) (f.bytes!, f.extension ?? 'jpg'),
    ];
    if (images.isNotEmpty) await _processImages(images);
  }

  Future<void> _pickCamera() async {
    final photo = await takePhoto();
    if (photo == null) return;
    await _processImages([(photo.bytes, photo.extension)]);
  }

  Future<void> _pickVideo() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.video,
      withData: false,
    );
    final path = result?.files.single.path;
    if (path == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      const channel = MethodChannel('zebraguardian/video_frames');
      final frames = await channel.invokeListMethod<Uint8List>('frames', {
        'path': path,
      });
      if (!mounted) return;
      if (frames == null || frames.isEmpty) {
        setState(() {
          _busy = false;
          _error = context.strings.pantryVideoUnavailable;
        });
        return;
      }
      await _processImages([for (final f in frames) (f, 'jpg')]);
    } on MissingPluginException {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = context.strings.pantryVideoUnavailable;
      });
    }
  }

  Future<void> _saveAll() async {
    var saved = 0;
    for (final r in _rows ?? const <_Row>[]) {
      final name = r.name.text.trim();
      if (name.isEmpty) continue;
      await widget.repository.addPantryItem(
        name: name,
        quantity: double.tryParse(r.qty.text.trim()) ?? 1,
        expiryDate: r.item.expiryDate,
      );
      saved++;
    }
    if (!mounted) return;
    Navigator.of(context).pop(saved);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Scaffold(
      appBar: AppBar(title: Text(s.importPantryPhotoTitle)),
      body: SafeArea(child: _rows == null ? _start(s) : _review(s)),
    );
  }

  Widget _start(AppStrings s) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text(s.importPantryPhotoBody),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            const Icon(Icons.lock_outline, size: 18),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(s.pantryCapturePrivacy)),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        if (_busy)
          const Center(child: CircularProgressIndicator())
        else ...[
          FilledButton.icon(
            onPressed: _pickCamera,
            icon: const Icon(Icons.photo_camera),
            label: Text(s.takePhotoAction),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: _pickPhotos,
            icon: const Icon(Icons.photo_library_outlined),
            label: Text(s.pantryChoosePhotosAction),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: _pickVideo,
            icon: const Icon(Icons.videocam_outlined),
            label: Text(s.pantryChooseVideoAction),
          ),
        ],
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.lg),
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
      ],
    );
  }

  Widget _review(AppStrings s) {
    final rows = _rows!;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text(s.pantryPhotoReviewBody),
              if (_summary?.total != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Total \$${_summary!.total!.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              for (var i = 0; i < rows.length; i++)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: rows[i].name,
                                maxLines: 2,
                                decoration: InputDecoration(
                                  labelText: s.productNameLabel,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              tooltip: 'Remove',
                              onPressed: () => setState(() => rows.removeAt(i)),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            SizedBox(
                              width: 110,
                              child: TextField(
                                controller: rows[i].qty,
                                decoration: InputDecoration(
                                  labelText: s.quantityLabel,
                                ),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                              ),
                            ),
                            if (rows[i].item.upc != null)
                              Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: Text('UPC ${rows[i].item.upc}'),
                              ),
                            if (rows[i].item.expiryDate != null)
                              Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: Text(
                                  s.useByLabel(
                                    '${rows[i].item.expiryDate!.month}/${rows[i].item.expiryDate!.day}/${rows[i].item.expiryDate!.year}',
                                  ),
                                ),
                              ),
                          ],
                        ),
                        Wrap(
                          spacing: AppSpacing.sm,
                          children: [
                            if (rows[i].item.needsCheck)
                              const Chip(
                                avatar: Icon(Icons.help_outline, size: 16),
                                label: Text('Check this'),
                              ),
                            if (rows[i].item.glutenFreeClaim)
                              Chip(
                                avatar: const Icon(
                                  Icons.check_circle,
                                  size: 16,
                                ),
                                label: Text(s.pantryGlutenFreeClaimLabel),
                              ),
                            if (rows[i].item.glutenRisk)
                              Chip(
                                avatar: const Icon(
                                  Icons.warning_amber,
                                  size: 16,
                                ),
                                label: Text(s.pantryGlutenRiskLabel),
                              ),
                            for (final hint in rows[i].item.allergenHints)
                              Chip(
                                avatar: const Icon(
                                  Icons.warning_amber,
                                  size: 16,
                                ),
                                label: Text(
                                  '${s.pantryAllergenHintLabel}: $hint',
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            pageBottomInset(context, AppSpacing.lg),
          ),
          child: FilledButton.icon(
            onPressed: rows.isEmpty ? null : _saveAll,
            icon: const Icon(Icons.download_done),
            label: Text(s.pantrySaveAllAction(rows.length)),
          ),
        ),
      ],
    );
  }
}
