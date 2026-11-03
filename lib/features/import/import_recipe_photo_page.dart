import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../theme.dart';
import '../recipes/recipe_form_page.dart';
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
          _error = 'That photo could not be read. Try again with the '
              'page flat and well lit.';
        });
        return;
      }
      final lines = await recognizePhotoLines(
        bytes,
        extension: file.extension ?? 'jpg',
      );
      if (!mounted) return;
      final draft = parseRecipeLines(lines);
      if (draft.isEmpty) {
        setState(() {
          _busy = false;
          _error = 'No recipe could be picked out of that photo. A '
              'straight-on photo of the whole page, title included, '
              'reads best. Or add the recipe by hand instead.';
        });
        return;
      }
      setState(() => _busy = false);
      final formResult = await Navigator.of(context).push<RecipeFormResult>(
        MaterialPageRoute(
          builder: (_) => RecipeFormPage(
            heading: 'Review the recipe',
            intro: 'This is what the photo read. Check the title, '
                'ingredients and steps against the page and fix '
                'anything the read got wrong, then save.',
            initialTitle: draft.title,
            initialSource: 'Cookbook photo',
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
        _error = 'The photo could not be read ($e). It stays on your '
            'device either way; nothing was sent anywhere.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Import a recipe photo')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Photograph one cookbook or magazine page. The text '
                'is read on this device only, split into title, '
                'ingredients and steps, and shown to you for review '
                'before the recipe is saved.',
              ),
              const SizedBox(height: AppSpacing.lg),
              if (_busy)
                const Center(child: CircularProgressIndicator())
              else
                FilledButton.icon(
                  onPressed: _pick,
                  icon: const Icon(Icons.photo_camera),
                  label: const Text('Choose a page photo'),
                ),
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
