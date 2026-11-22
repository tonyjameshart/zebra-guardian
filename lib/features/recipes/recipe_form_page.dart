import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../import/recipe_text.dart';
import '../pantry/pantry.dart';
import '../voice/voice_text_field.dart';

/// The values from the recipe form, handed back to whichever flow
/// opened it (add by hand, edit, or photo import review).
class RecipeFormResult {
  const RecipeFormResult({
    required this.title,
    required this.source,
    required this.ingredients,
    required this.steps,
    required this.notes,
  });

  final String title;
  final String source;
  final List<String> ingredients;
  final List<String> steps;
  final String notes;
}

/// One form for every way a recipe gets in: typed by hand, edited,
/// or reviewed after a cookbook photo import. Ingredients and steps
/// are one-per-line text areas, matching how they are stored and
/// shown, so what the user sees here is what the recipe becomes.
class RecipeFormPage extends StatefulWidget {
  const RecipeFormPage({
    super.key,
    required this.heading,
    this.initialTitle = '',
    this.initialSource = '',
    this.initialIngredients = const [],
    this.initialSteps = const [],
    this.initialNotes = '',
    this.intro,
    this.repository,
  });

  final String heading;
  final String initialTitle;
  final String initialSource;
  final List<String> initialIngredients;
  final List<String> initialSteps;
  final String initialNotes;

  /// Optional explanatory text shown above the form (the photo
  /// import uses it to set expectations about the read).
  final String? intro;

  /// When set (the photo-import review and the recipes page
  /// pass it), the form shows how the ingredients stand against
  /// the pantry under the ingredients field. Null keeps the
  /// form storage-free, as before.
  final LogRepository? repository;

  @override
  State<RecipeFormPage> createState() => _RecipeFormPageState();
}

class _RecipeFormPageState extends State<RecipeFormPage> {
  late final _titleController = TextEditingController(text: widget.initialTitle);
  late final _sourceController =
      TextEditingController(text: widget.initialSource);
  late final _ingredientsController =
      TextEditingController(text: widget.initialIngredients.join('\n'));
  late final _stepsController =
      TextEditingController(text: widget.initialSteps.join('\n'));
  late final _notesController = TextEditingController(text: widget.initialNotes);

  @override
  void dispose() {
    _titleController.dispose();
    _sourceController.dispose();
    _ingredientsController.dispose();
    _stepsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  static List<String> _linesOf(String text) => [
        for (final line in text.split('\n'))
          if (line.trim().isNotEmpty) line.trim(),
      ];

  void _save() {
    Navigator.of(context).pop(
      RecipeFormResult(
        title: _titleController.text.trim(),
        source: _sourceController.text.trim(),
        ingredients: _linesOf(_ingredientsController.text),
        steps: _linesOf(_stepsController.text),
        notes: _notesController.text.trim(),
      ),
    );
  }

  Widget _ingredientStockSection(BuildContext context) {
    final lines = _linesOf(_ingredientsController.text);
    if (lines.isEmpty) return const SizedBox.shrink();

    final s = context.strings;
    final theme = Theme.of(context);

    return StreamBuilder<List<PantryItem>>(
      stream: widget.repository!.watchPantryItems(),
      builder: (context, snapshot) {
        final items = snapshot.data ?? const <PantryItem>[];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.ingredientStockTitle, style: theme.textTheme.titleSmall),
            ...lines.map((line) {
              final parse = parseIngredientLine(line);
              final stock = ingredientStockFor(parse.name, items);

              String qtyStr = '';
              if (parse.quantity != null) {
                final q = parse.quantity!;
                qtyStr = q == q.toInt() ? q.toInt().toString() : q.toStringAsFixed(1);
                if (parse.unit != null && parse.unit!.isNotEmpty) {
                  qtyStr += ' ${parse.unit}';
                }
              }

              String displayText;
              if (parse.quantity != null) {
                displayText = '$qtyStr · ${parse.name}';
              } else {
                displayText = parse.name;
              }

              Color statusColor;
              String statusText;
              switch (stock) {
                case IngredientStock.inStock:
                  statusColor = theme.colorScheme.primary;
                  statusText = s.inPantryLabel;
                  break;
                case IngredientStock.low:
                  statusColor = context.tokens.caution;
                  statusText = s.pillLow;
                  break;
                case IngredientStock.missing:
                  statusColor = theme.textTheme.bodyMedium?.color ?? Colors.grey;
                  statusText = s.notInPantryLabel;
                  break;
              }

              return Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(displayText, style: theme.textTheme.bodyMedium),
                    ),
                    const SizedBox(width: 8),
                    Text(statusText, style: theme.textTheme.bodyMedium?.copyWith(color: statusColor)),
                  ],
                ),
              );
            }),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.heading)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            if (widget.intro != null) ...[
              Text(widget.intro!),
              const SizedBox(height: AppSpacing.lg),
            ],
            VoiceTextField(
              controller: _titleController,
              labelText: context.strings.recipeTitleLabel,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.md),
            VoiceTextField(
              controller: _sourceController,
              labelText: context.strings.recipeSourceLabel,
              hintText: context.strings.recipeSourceHint,
            ),
            const SizedBox(height: AppSpacing.md),
            VoiceTextField(
              controller: _ingredientsController,
              labelText: context.strings.recipeIngredientsLabel,
              alignLabelWithHint: true,
              maxLines: 8,
              onChanged: (_) => setState(() {}),
            ),
            if (widget.repository != null) ...[
              const SizedBox(height: AppSpacing.md),
              _ingredientStockSection(context),
            ],
            const SizedBox(height: AppSpacing.md),
            VoiceTextField(
              controller: _stepsController,
              labelText: context.strings.recipeStepsLabel,
              alignLabelWithHint: true,
              maxLines: 8,
            ),
            const SizedBox(height: AppSpacing.md),
            VoiceTextField(
              controller: _notesController,
              labelText: context.strings.notesOptional,
              hintText: context.strings.recipeNotesHint,
              alignLabelWithHint: true,
              maxLines: 3,
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: _titleController.text.trim().isEmpty ? null : _save,
              icon: const Icon(Icons.save),
              label: Text(context.strings.saveRecipeAction),
            ),
          ],
        ),
      ),
    );
  }
}