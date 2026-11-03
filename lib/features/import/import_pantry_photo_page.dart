import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../theme.dart';
import 'pantry_photo.dart';
import 'photo_text.dart';

/// Import a pantry item from a photo of its packaging: the photo is
/// read on the device, a name and use-by date are guessed from the
/// packaging text, and the user confirms or fixes both before the
/// item is saved. The packaging text lines stay visible as chips so
/// the real product name is one tap away when the guess is wrong.
class ImportPantryPhotoPage extends StatefulWidget {
  const ImportPantryPhotoPage({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<ImportPantryPhotoPage> createState() => _ImportPantryPhotoPageState();
}

class _ImportPantryPhotoPageState extends State<ImportPantryPhotoPage> {
  PantryGuess? _guess;
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  DateTime? _expiry;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        withData: true,
      );
      if (result == null || result.files.isEmpty) {
        setState(() => _busy = false);
        return;
      }
      final file = result.files.single;
      final bytes = file.bytes;
      if (bytes == null) {
        setState(() {
          _busy = false;
          _error = 'That photo could not be read. Try taking it again '
              'with the package flat and well lit.';
        });
        return;
      }
      final lines = await recognizePhotoLines(
        bytes,
        extension: file.extension ?? 'jpg',
      );
      if (!mounted) return;
      if (lines.isEmpty) {
        setState(() {
          _busy = false;
          _error = 'No text could be read in that photo. A straight-on '
              'photo of the front of the package, in good light, '
              'reads best. Or add the item by hand instead.';
        });
        return;
      }
      final guess = guessPantryFromLines(lines);
      setState(() {
        _busy = false;
        _guess = guess;
        _nameController.text = guess.name ?? '';
        _expiry = guess.expiryDate;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'The photo could not be read ($e). It stays on your '
            'device either way; nothing was sent anywhere.';
      });
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    await widget.repository.addPantryItem(
      name: name,
      quantity: double.tryParse(_quantityController.text.trim()) ?? 1,
      expiryDate: _expiry,
    );
    if (!mounted) return;
    Navigator.of(context).pop(name);
  }

  Future<void> _pickExpiry() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiry ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked != null) setState(() => _expiry = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Import from a photo')),
      body: SafeArea(
        child: _guess == null ? _startView(context) : _reviewView(context),
      ),
    );
  }

  Widget _startView(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Photograph the front of the package. The text is read on '
            'this device only, and you confirm the name and date '
            'before anything is saved to the pantry.',
          ),
          const SizedBox(height: AppSpacing.lg),
          if (_busy)
            const Center(child: CircularProgressIndicator())
          else
            FilledButton.icon(
              onPressed: _pick,
              icon: const Icon(Icons.photo_camera),
              label: const Text('Choose a packaging photo'),
            ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
    );
  }

  Widget _reviewView(BuildContext context) {
    final guess = _guess!;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        const Text(
          'Check the guess against the package. If the name is wrong, '
          'tap the right line from the photo below.',
        ),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          controller: _nameController,
          decoration: const InputDecoration(labelText: 'Product name'),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _quantityController,
                decoration: const InputDecoration(labelText: 'Quantity'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickExpiry,
                icon: const Icon(Icons.event),
                label: Text(
                  _expiry == null
                      ? 'Set use-by date'
                      : 'Use by ${_expiry!.month}/${_expiry!.day}/${_expiry!.year}',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Lines read from the photo',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final line in guess.lines.take(24))
              ActionChip(
                label: Text(line),
                onPressed: () =>
                    setState(() => _nameController.text = line),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton.icon(
          onPressed: _nameController.text.trim().isEmpty ? null : _save,
          icon: const Icon(Icons.download_done),
          label: const Text('Add to pantry'),
        ),
      ],
    );
  }
}
