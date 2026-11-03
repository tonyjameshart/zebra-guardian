import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/core/database/app_database.dart';
import 'package:zebra_guardian/core/database/log_repository.dart';
import 'package:zebra_guardian/features/import/recipe_text.dart';

void main() {
  test('parses a cookbook page with headers', () {
    final draft = parseRecipeLines(const [
      'Rustic Tomato Soup',
      'Serves 4',
      'Ingredients',
      '2 tbsp olive oil',
      '1 onion, diced',
      'For the base:',
      '400 g chopped tomatoes',
      '½ tsp salt',
      'Directions',
      '1. Heat the oil in a large pot.',
      '2. Add the onion and cook until soft,',
      'about 5 minutes.',
      '3. Stir in the tomatoes and simmer 20 minutes.',
    ]);
    expect(draft.title, 'Rustic Tomato Soup');
    expect(draft.notes, 'Serves 4');
    expect(draft.ingredients, [
      '2 tbsp olive oil',
      '1 onion, diced',
      'For the base:',
      '400 g chopped tomatoes',
      '½ tsp salt',
    ]);
    expect(draft.steps.length, 3);
    expect(draft.steps[0], 'Heat the oil in a large pot.');
    expect(draft.steps[1], contains('about 5 minutes.'));
  });

  test('parses a headerless magazine page by shape', () {
    final draft = parseRecipeLines(const [
      'Weeknight Rice Bowls',
      'A fast dinner for busy evenings.',
      '2 cups cooked rice',
      '1 can black beans, drained',
      '1 avocado, sliced',
      'Warm the beans in a small saucepan with a pinch of cumin and salt.',
      'Divide the rice between bowls and top with beans and avocado.',
    ]);
    expect(draft.title, 'Weeknight Rice Bowls');
    expect(draft.ingredients.length, 3);
    expect(draft.steps.length, 2);
    expect(draft.steps.first, startsWith('Warm the beans'));
  });

  test('returns an empty draft for non-recipe text', () {
    final draft = parseRecipeLines(const ['Chapter 4', 'It was a dark night']);
    expect(draft.title, 'Chapter 4');
    expect(draft.ingredients, isEmpty);
    expect(draft.steps, isEmpty);
  });

  group('repository', () {
    late AppDatabase db;
    late LogRepository repo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = LogRepository(db);
    });

    tearDown(() async => db.close());

    test('recipes round-trip, update, snapshot and delete', () async {
      final saved = await repo.addRecipe(
        title: 'Pancakes',
        source: 'Cookbook photo',
        ingredients: const ['200 g flour', '2 eggs'],
        steps: const ['Mix.', 'Fry.'],
        notes: 'Serves 3',
      );
      var all = await repo.recipes();
      expect(all, hasLength(1));
      expect(all.single.title, 'Pancakes');
      expect(all.single.ingredients, ['200 g flour', '2 eggs']);
      expect(all.single.steps, ['Mix.', 'Fry.']);

      await repo.updateRecipe(saved.copyWith(title: 'GF Pancakes'));
      all = await repo.recipes();
      expect(all.single.title, 'GF Pancakes');

      final snapshot = await repo.dumpAllData();
      expect((snapshot['recipes'] as List).length, 1);

      await repo.deleteRecipe(saved.id);
      all = await repo.recipes();
      expect(all, isEmpty);
    });

    test('restore brings recipes back from a snapshot', () async {
      await repo.addRecipe(
        title: 'Soup',
        ingredients: const ['1 onion'],
        steps: const ['Boil.'],
      );
      final snapshot = await repo.dumpAllData();
      await repo.restoreAllData(snapshot);
      final all = await repo.recipes();
      expect(all, hasLength(1));
      expect(all.single.title, 'Soup');
    });
  });
}
