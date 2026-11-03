import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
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
        builder: (_) => const RecipeFormPage(heading: 'Add a recipe'),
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
      MaterialPageRoute(
        builder: (_) => ImportRecipePhotoPage(repository: repository),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recipes')),
      body: SafeArea(
        child: StreamBuilder<List<Recipe>>(
          stream: repository.watchRecipes(),
          builder: (context, snapshot) {
            final recipes = snapshot.data ?? const <Recipe>[];
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                const Text(
                  'Recipes you keep. Add one by hand, or photograph a '
                  'cookbook or magazine page and check the read before '
                  'it is saved.',
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _importPhoto(context),
                        icon: const Icon(Icons.photo_camera),
                        label: const Text('Photo import'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _addByHand(context),
                        icon: const Icon(Icons.add),
                        label: const Text('Add by hand'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                if (recipes.isEmpty)
                  const Column(
                    children: [
                      ZebraMascot(size: 110),
                      SizedBox(height: AppSpacing.sm),
                      Text(
                        'No recipes yet. Photograph a favorite page '
                        'before the cookbook goes back to the shelf.',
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
                            '${recipe.ingredients.length} ingredients',
                            '${recipe.steps.length} steps',
                          ].join(' · '),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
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
