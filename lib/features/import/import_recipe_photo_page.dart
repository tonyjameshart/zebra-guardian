import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../recipes/recipe_form_page.dart';
import 'photo_capture.dart';
import 'photo_text.dart';
import 'recipe_text.dart';

/// Import a recipe from a photo of a cookbook or magazine page:
/// the page text is read on the device, split into title,
/// ingredients and steps, and handed to the recipe form for review
/// before anything is saved. A page with small print or a photo at
/// an angle will read imperfectly; the form is where that gets
/// fixed, and the recipe is only saved from there.
class ImportRecipePhotoPage extends StatefulWidget {
  const ImportRecipePhotoPage({super.key, required this.repository});

  final LogRepository repository;

  @override
  State<ImportRecipePhotoPage> createState() => _ImportRecipePhotoPageState();
}

class _ImportRecipePhotoPageState extends State<ImportRecipePhotoPage> {
  String? _error;
  bool _busy = false;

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
          _error = context.strings.photoPageUnreadable;
        });
        return;
      }
      await _process(bytes, file.extension ?? 'jpg');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = context.strings.photoReadError('$e');
      });
    }
  }

  /// The camera path into the same processing (v17).
  Future<void> _pickCamera() async {
    final photo = await takePhoto();
    if (photo == null || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _process(photo.bytes, photo.extension);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = context.strings.photoReadError('$e');
      });
    }
  }

  Future<void> _process(Uint8List bytes, String extension) async {
    try {
      final lines = await recognizePhotoLines(
        bytes,
        extension: extension,
      );
      if (!mounted) return;
      final draft = parseRecipeLines(lines);
      if (draft.isEmpty) {
        setState(() {
          _busy = false;
          _error = context.strings.photoNoRecipeFound;
        });
        return;
      }
      setState(() => _busy = false);
      final formResult = await Navigator.of(context).push<RecipeFormResult>(
        MaterialPageRoute(
          builder: (_) => RecipeFormPage(
            heading: context.strings.reviewRecipeHeading,
            intro: context.strings.reviewRecipeIntro,
            initialTitle: draft.title,
            initialSource: context.strings.cookbookPhotoSource,
            initialIngredients: draft.ingredients,
            initialSteps: draft.steps,
            initialNotes: draft.notes,
          ),
        ),
      );
      if (formResult == null) return;
      await widget.repository.addRecipe(
        title: formResult.title,
        source: formResult.source,
        ingredients: formResult.ingredients,
        steps: formResult.steps,
        notes: formResult.notes,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = context.strings.photoReadError('$e');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.strings.importRecipePhotoTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.strings.importRecipePhotoBody),
              const SizedBox(height: AppSpacing.lg),
              if (_busy)
                const Center(child: CircularProgressIndicator())
              else ...[
                FilledButton.icon(
                  onPressed: _pickCamera,
                  icon: const Icon(Icons.photo_camera),
                  label: Text(context.strings.takePhotoAction),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: _pick,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(context.strings.choosePagePhotoAction),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.lg),
                Text(
                  _error!,
                  style:
                      TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
