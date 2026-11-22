import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import '../../theme/zebra_mascot.dart';
import '../import/import_recipe_photo_page.dart';
import 'recipe.dart';
import 'recipe_detail_page.dart';
import 'recipe_form_page.dart';

/// Recipes: what the user keeps to cook from, typed in by hand or
/// imported from a cookbook or magazine photo. Reached from the
/// Pantry tab, where the ingredients for them live.
class RecipesPage extends StatelessWidget {
  const RecipesPage({super.key, required this.repository});

  final LogRepository repository;

  Future<void> _addByHand(BuildContext context) async {
    final result = await Navigator.of(context).push<RecipeFormResult>(
      MaterialPageRoute(
        builder: (_) =>
            RecipeFormPage(
              heading: context.strings.addRecipeHeading,
              repository: repository,
            ),
      ),
    );
    if (result == null) return;
    await repository.addRecipe(
      title: result.title,
      source: result.source,
      ingredients: result.ingredients,
      steps: result.steps,
      notes: result.notes,
    );
  }

  Future<void> _importPhoto(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ImportRecipePhotoPage(repository: repository),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.strings.recipesTitle)),
      body: SafeArea(
        child: StreamBuilder<List<Recipe>>(
          stream: repository.watchRecipes(),
          builder: (context, snapshot) {
            final recipes = snapshot.data ?? const <Recipe>[];
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                Text(context.strings.recipesIntro),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _importPhoto(context),
                        icon: const Icon(Icons.photo_camera),
                        label: Text(context.strings.photoImportAction),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _addByHand(context),
                        icon: const Icon(Icons.add),
                        label: Text(context.strings.addByHand),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                if (recipes.isEmpty)
                  Column(
                    children: [
                      const ZebraMascot(size: 110),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        context.strings.recipesEmpty,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  )
                else
                  for (final recipe in recipes)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.menu_book),
                        title: Text(recipe.title),
                        subtitle: Text(
                          [
                            if (recipe.source.isNotEmpty) recipe.source,
                            context.strings
                                .recipeIngredientsCount(recipe.ingredients.length),
                            context.strings
                                .recipeStepsCount(recipe.steps.length),
                          ].join(' · '),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => RecipeDetailPage(
                              repository: repository,
                              recipeId: recipe.id,
                            ),
                          ),
                        ),
                      ),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}
