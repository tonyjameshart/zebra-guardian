// Receipts restock the pantry on confirm. Matching names gain quantity,
// which clears them from the shopping list. Nothing is saved before
// the user confirms in the review view.

import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import 'photo_capture.dart';
import 'photo_text.dart';
import 'receipt_text.dart';

class ImportReceiptPage extends StatefulWidget {
  const ImportReceiptPage({super.key, required this.repository});
  final LogRepository repository;

  @override
  State<ImportReceiptPage> createState() => _ImportReceiptPageState();
}

class _ImportReceiptPageState extends State<ImportReceiptPage> {
  bool _busy = false;
  String? _error;
  List<ReceiptLine>? _lines;
  ReceiptSummary? _summary;

  Future<void> _pick() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    if (result == null) return;
    if (result.files.single.bytes == null) {
      setState(() => _error = context.strings.photoPackageUnreadable);
      return;
    }
    await _process(result.files.single.bytes!, result.files.single.extension!);
  }

  Future<void> _pickCamera() async {
    final photo = await takePhoto();
    if (photo == null) return;
    await _process(photo.bytes, photo.extension);
  }

  Future<void> _process(Uint8List bytes, String extension) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final lines = await recognizePhotoLinesTiled(bytes, extension: extension);
      if (lines.isEmpty) {
        setState(() {
          _busy = false;
          _error = context.strings.photoNoTextFound;
        });
        return;
      }
      final parsed = parseReceiptLines(lines);
      if (parsed.isEmpty) {
        setState(() {
          _busy = false;
          _error = context.strings.receiptNoItems;
        });
        return;
      }
      setState(() {
        _lines = parsed;
        _summary = parseReceiptSummary(lines);
        _busy = false;
      });
    } catch (_) {
      setState(() {
        _busy = false;
        _error = context.strings.photoPackageUnreadable;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.strings.importReceiptTitle)),
      body: SafeArea(
        child: _lines == null
            ? _startView
            : ReceiptReviewView(
                lines: _lines!,
                summary: _summary,
                onConfirm: _saveConfirmed,
              ),
      ),
    );
  }

  Widget get _startView {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(context.strings.importReceiptBody),
        const SizedBox(height: 24),
        if (_busy) const CircularProgressIndicator(),
        if (!_busy) ...[
          FilledButton.icon(
            onPressed: _pickCamera,
            icon: const Icon(Icons.photo_camera),
            label: Text(context.strings.takePhotoAction),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _pick,
            icon: const Icon(Icons.photo_library_outlined),
            label: Text(context.strings.chooseReceiptPhotoAction),
          ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 24),
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
      ],
    );
  }

  Future<void> _saveConfirmed(List<ReceiptLine> confirmed) async {
    for (final line in confirmed) {
      await widget.repository.addReceiptLineToPantry(
        name: line.name,
        quantity: line.quantity,
      );
    }
    if (!mounted) return;
    Navigator.of(context).pop(confirmed.length);
  }
}

class ReceiptReviewView extends StatefulWidget {
  const ReceiptReviewView({
    super.key,
    required this.lines,
    required this.onConfirm,
    this.summary,
  });
  final List<ReceiptLine> lines;
  final ReceiptSummary? summary;
  final Future<void> Function(List<ReceiptLine> confirmed) onConfirm;

  @override
  State<ReceiptReviewView> createState() => _ReceiptReviewViewState();
}

class _RowState {
  _RowState(this.nameCtrl, this.qtyCtrl, this.include);
  final TextEditingController nameCtrl;
  final TextEditingController qtyCtrl;
  bool include;
}

class _ReceiptReviewViewState extends State<ReceiptReviewView> {
  late List<_RowState> _rows;

  @override
  void initState() {
    super.initState();
    _rows = widget.lines.map((line) {
      final nameCtrl = TextEditingController(text: line.name);
      final qtyStr = line.quantity % 1 == 0
          ? line.quantity.toInt().toString()
          : line.quantity.toStringAsFixed(1);
      final qtyCtrl = TextEditingController(text: qtyStr);
      return _RowState(nameCtrl, qtyCtrl, line.routesToPantry);
    }).toList();
  }

  @override
  void dispose() {
    for (final row in _rows) {
      row.nameCtrl.dispose();
      row.qtyCtrl.dispose();
    }
    super.dispose();
  }

  bool get _canConfirm => widget.lines.any((line) {
    final idx = widget.lines.indexOf(line);
    final r = _rows[idx];
    return r.include && r.nameCtrl.text.trim().isNotEmpty;
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text(context.strings.receiptReviewBody),
              if (widget.summary?.total != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Subtotal \$${widget.summary!.subtotal?.toStringAsFixed(2) ?? '-'}'
                    ' · Tax \$${widget.summary!.tax?.toStringAsFixed(2) ?? '-'}'
                    ' · Total \$${widget.summary!.total!.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              const SizedBox(height: 16),
              ...widget.lines.map((line) {
                final idx = widget.lines.indexOf(line);
                final r = _rows[idx];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Checkbox(
                              value: r.include,
                              onChanged: (v) => setState(() => r.include = v!),
                            ),
                            Expanded(
                              child: TextField(
                                controller: r.nameCtrl,
                                maxLines: 2,
                                decoration: InputDecoration(
                                  labelText: context.strings.nameLabel,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            SizedBox(
                              width: 110,
                              child: TextField(
                                controller: r.qtyCtrl,
                                decoration: InputDecoration(
                                  labelText: context.strings.quantityLabel,
                                ),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            if (line.price != null)
                              Text('\$${line.price!.toStringAsFixed(2)}'),
                            if (line.upc != null)
                              Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: Text('UPC ${line.upc}'),
                              ),
                          ],
                        ),
                        if (line.allergenHints.isNotEmpty)
                          Wrap(
                            spacing: AppSpacing.sm,
                            children: [
                              for (final hint in line.allergenHints)
                                Chip(
                                  avatar: const Icon(
                                    Icons.warning_amber,
                                    size: 16,
                                  ),
                                  label: Text(
                                    '${context.strings.pantryAllergenHintLabel}: $hint',
                                  ),
                                ),
                            ],
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.only(
            bottom: pageBottomInset(context, AppSpacing.lg),
          ),
          child: FilledButton.icon(
            icon: const Icon(Icons.download_done),
            label: Text(context.strings.receiptConfirmAction),
            onPressed: _canConfirm
                ? () async {
                    final confirmed = <ReceiptLine>[];
                    for (var i = 0; i < widget.lines.length; i++) {
                      final line = widget.lines[i];
                      final r = _rows[i];
                      if (r.include && r.nameCtrl.text.trim().isNotEmpty) {
                        confirmed.add(
                          ReceiptLine(
                            name: r.nameCtrl.text.trim(),
                            quantity:
                                double.tryParse(r.qtyCtrl.text) ??
                                line.quantity,
                            price: line.price,
                            isFood: line.isFood,
                            raw: line.raw,
                          ),
                        );
                      }
                    }
                    await widget.onConfirm(confirmed);
                  }
                : null,
          ),
        ),
      ],
    );
  }
}
