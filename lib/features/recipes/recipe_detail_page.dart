import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import 'recipe.dart';
import 'recipe_form_page.dart';

/// One recipe, readable while cooking: ingredients as a checklist
/// of lines, steps numbered, notes kept. Edit runs through the same
/// form everything else uses; delete asks first.
class RecipeDetailPage extends StatelessWidget {
  const RecipeDetailPage({
    super.key,
    required this.repository,
    required this.recipeId,
  });

  final LogRepository repository;
  final String recipeId;

  Future<void> _edit(BuildContext context, Recipe recipe) async {
    final result = await Navigator.of(context).push<RecipeFormResult>(
      MaterialPageRoute(
        builder: (_) => RecipeFormPage(
          repository: repository,
          heading: context.strings.editRecipeHeading,
          initialTitle: recipe.title,
          initialSource: recipe.source,
          initialIngredients: recipe.ingredients,
          initialSteps: recipe.steps,
          initialNotes: recipe.notes,
        ),
      ),
    );
    if (result == null) return;
    await repository.updateRecipe(
      recipe.copyWith(
        title: result.title,
        source: result.source,
        ingredients: result.ingredients,
        steps: result.steps,
        notes: result.notes,
      ),
    );
  }

  Future<void> _delete(BuildContext context, Recipe recipe) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.strings.deleteRecipeTitle),
        content: Text(context.strings.deleteRecipeBody(recipe.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.strings.keepItAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.strings.deleteAction),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await repository.deleteRecipe(recipe.id);
    if (!context.mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return StreamBuilder<List<Recipe>>(
      stream: repository.watchRecipes(),
      builder: (context, snapshot) {
        final recipes = snapshot.data ?? const <Recipe>[];
        Recipe? recipe;
        for (final r in recipes) {
          if (r.id == recipeId) recipe = r;
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(recipe?.title ?? context.strings.recipeFallbackTitle),
            actions: [
              if (recipe != null) ...[
                IconButton(
                  icon: const Icon(Icons.edit),
                  tooltip: context.strings.editRecipeTooltip,
                  onPressed: () => _edit(context, recipe!),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: context.strings.deleteRecipeTooltip,
                  onPressed: () => _delete(context, recipe!),
                ),
              ],
            ],
          ),
          body: SafeArea(
            child: recipe == null
                ? Center(child: Text(context.strings.recipeGone))
                : ListView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    children: [
                      if (recipe.source.isNotEmpty) ...[
                        Text(
                          recipe.source,
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      Text(
                        context.strings.ingredients,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      for (final ingredient in recipe.ingredients)
                        Padding(
                          padding:
                              const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('• '),
                              Expanded(child: Text(ingredient)),
                            ],
                          ),
                        ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        context.strings.stepsTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      for (var i = 0; i < recipe.steps.length; i++)
                        Padding(
                          padding:
                              const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${i + 1}. '),
                              Expanded(child: Text(recipe.steps[i])),
                            ],
                          ),
                        ),
                      if (recipe.notes.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          context.strings.notesTitle,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(recipe.notes),
                      ],
                    ],
                  ),
          ),
        );
      },
    );
  }
}
