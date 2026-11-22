/// Splits the recognized text lines of a cookbook or magazine page
/// into a recipe: title, ingredients, and steps. Pages vary, so the
/// parser leans on the two anchors most printed recipes share: an
/// "Ingredients" header and a directions header ("Directions",
/// "Instructions", "Method", "Preparation"). Without headers it
/// falls back to shape: the ingredient block is the run of lines
/// that start with a quantity, and everything after it is steps.
/// The review form shows all three parts for editing, so a rough
/// split is a starting point, never the final word.
library;
import '../pantry/pantry.dart';

class RecipeDraft {
  const RecipeDraft({
    required this.title,
    required this.ingredients,
    required this.steps,
    required this.notes,
  });

  final String title;
  final List<String> ingredients;
  final List<String> steps;

  /// Serves/yield/time lines and page descriptions, kept together.
  final String notes;

  bool get isEmpty =>
      title.isEmpty && ingredients.isEmpty && steps.isEmpty;
}

final _ingredientsHeader = RegExp(
  r'^ingredients:?$',
  caseSensitive: false,
);
final _stepsHeader = RegExp(
  r'^(directions|instructions|method|preparation|steps|to make):?$',
  caseSensitive: false,
);
final _servesLine = RegExp(
  r'^(serves|makes|yield|prep|cook|total time|servings)\b',
  caseSensitive: false,
);
final _quantityStart = RegExp(
  r'^[•\-\*]?\s*(\d|[¼½¾⅓⅔⅛]|one |two |three )',
  caseSensitive: false,
);
final _stepNumber = RegExp(
  r'^(step\s+)?\d+\s*[.)]\s+',
  caseSensitive: false,
);

RecipeDraft parseRecipeLines(List<String> rawLines) {
  final lines = [
    for (final raw in rawLines)
      if (raw.trim().isNotEmpty) raw.trim(),
  ];
  var title = '';
  final ingredients = <String>[];
  final steps = <String>[];
  final notes = <String>[];

  // Modes: 0 title zone, 1 ingredients, 2 steps.
  var mode = 0;
  var sawHeaders = false;

  void addStep(String line) {
    final cleaned = line.replaceFirst(_stepNumber, '');
    if (steps.isNotEmpty &&
        cleaned.isNotEmpty &&
        cleaned[0].toLowerCase() == cleaned[0] &&
        cleaned[0].toUpperCase() != cleaned[0]) {
      // A lowercase start mid-recipe is a wrapped step continuation.
      steps[steps.length - 1] = '${steps.last} $cleaned';
    } else {
      steps.add(cleaned);
    }
  }

  for (final line in lines) {
    if (_ingredientsHeader.hasMatch(line)) {
      mode = 1;
      sawHeaders = true;
      continue;
    }
    if (_stepsHeader.hasMatch(line)) {
      mode = 2;
      sawHeaders = true;
      continue;
    }
    if (_servesLine.hasMatch(line)) {
      notes.add(line);
      continue;
    }

    switch (mode) {
      case 0:
        if (title.isEmpty && !_quantityStart.hasMatch(line)) {
          title = line;
        } else if (_quantityStart.hasMatch(line)) {
          mode = 1;
          ingredients.add(line.replaceFirst(RegExp(r'^[•\*]\s*'), ''));
        } else if (title.isNotEmpty) {
          // Description prose under the title.
          notes.add(line);
        }
      case 1:
        if (!sawHeaders && !_quantityStart.hasMatch(line) &&
            ingredients.length >= 2 &&
            line.length > 60) {
          // A long prose line after an ingredient run, in a page
          // without headers, starts the steps.
          mode = 2;
          addStep(line);
        } else {
          ingredients.add(line.replaceFirst(RegExp(r'^[•\*]\s*'), ''));
        }
      case 2:
        addStep(line);
    }
  }

  return RecipeDraft(
    title: title,
    ingredients: ingredients,
    steps: steps,
    notes: notes.join('\n'),
  );
}

class RecipeIngredient {
  const RecipeIngredient({
    this.quantity,
    this.unit,
    required this.name,
    required this.raw,
  });

  final double? quantity;
  final String? unit;
  final String name;
  final String raw; // the original line, trimmed
}

/// Parses one ingredient line into quantity / unit / name.
/// Handles quantities (integers, decimals, standard fractions like 1/2,
/// unicode fractions like ½ or 1½, and word numbers one..four).
/// Strips leading bullets (•, -, *). Matches known units case-insensitively.
/// Unit normalization mapping:
/// cups->cup, tablespoons->tablespoon, teaspoons->teaspoon, cans->can,
/// cloves->clove, packages->package.
/// g/gram/grams -> g, kg -> kg, ml -> ml, l/liter/liters -> l,
/// oz/ounce/ounces -> oz, lb/lbs/pound/pounds -> lb.
/// Other known units (tbsp, tsp, can, clove, package, pinch, bunch, slice)
/// are kept as their canonical singular form if pluralized in the input.
RecipeIngredient parseIngredientLine(String line) {
  var text = line.trim();
  if (text.startsWith('•') || text.startsWith('-') || text.startsWith('*')) {
    text = text.substring(1).trim();
  }

  double? quantity;
  String remaining = text;

  // 1. Word numbers
  final lower = remaining.toLowerCase();
  if (lower.startsWith('one ')) {
    quantity = 1.0;
    remaining = remaining.substring(4).trim();
  } else if (lower.startsWith('two ')) {
    quantity = 2.0;
    remaining = remaining.substring(4).trim();
  } else if (lower.startsWith('three ')) {
    quantity = 3.0;
    remaining = remaining.substring(5).trim();
  } else if (lower.startsWith('four ')) {
    quantity = 4.0;
    remaining = remaining.substring(5).trim();
  } else {
    // 2. Unicode fractions alone or after whole number
    final uniFracMatch = RegExp(r'^(\d+)?\s*([¼½¾⅓⅔⅛])').firstMatch(remaining);
    if (uniFracMatch != null) {
      double val = 0.0;
      if (uniFracMatch.group(1) != null) val += double.parse(uniFracMatch.group(1)!);
      switch (uniFracMatch.group(2)) {
        case '¼': val += 0.25; break;
        case '½': val += 0.5; break;
        case '¾': val += 0.75; break;
        case '⅓': val += 1 / 3; break;
        case '⅔': val += 2 / 3; break;
        case '⅛': val += 0.125; break;
      }
      quantity = val;
      remaining = remaining.substring(uniFracMatch.end).trim();
    } else {
      // A. Mixed number
      final mixedMatch = RegExp(r'^(\d+)\s+(\d+)/(\d+)\s*(.*)$').firstMatch(remaining);
      if (mixedMatch != null) {
        double val = double.parse(mixedMatch.group(1)!);
        val += double.parse(mixedMatch.group(2)!) / double.parse(mixedMatch.group(3)!);
        quantity = val;
        remaining = mixedMatch.group(4) ?? '';
      } else {
        // B. Simple fraction
        final simpleFracMatch = RegExp(r'^(\d+)/(\d+)\s*(.*)$').firstMatch(remaining);
        if (simpleFracMatch != null) {
          quantity = double.parse(simpleFracMatch.group(1)!) / double.parse(simpleFracMatch.group(2)!);
          remaining = simpleFracMatch.group(3) ?? '';
        } else {
          // C. Plain number or decimal
          final plainNum = RegExp(r'^(\d+(?:\.\d+)?)\s*(.*)$').firstMatch(remaining);
          if (plainNum != null) {
            quantity = double.parse(plainNum.group(1)!);
            remaining = plainNum.group(2) ?? '';
          }
        }
      }
    }
  }

  // 5. Check for unit
  String? unit;
  if (quantity != null) {
    final parts = remaining.split(RegExp(r'\s+'));
    if (parts.isNotEmpty) {
      final potentialUnit = parts[0].toLowerCase();
      const unitMap = {
        'cup': 'cup', 'cups': 'cup',
        'tbsp': 'tbsp', 'tablespoon': 'tablespoon', 'tablespoons': 'tablespoon',
        'tsp': 'tsp', 'teaspoon': 'teaspoon', 'teaspoons': 'teaspoon',
        'g': 'g', 'gram': 'g', 'grams': 'g',
        'kg': 'kg',
        'ml': 'ml',
        'l': 'l', 'liter': 'l', 'liters': 'l',
        'oz': 'oz', 'ounce': 'oz', 'ounces': 'oz',
        'lb': 'lb', 'lbs': 'lb', 'pound': 'lb', 'pounds': 'lb',
        'can': 'can', 'cans': 'can',
        'clove': 'clove', 'cloves': 'clove',
        'package': 'package', 'packages': 'package',
        'pinch': 'pinch', 'pinches': 'pinch',
        'bunch': 'bunch', 'bunches': 'bunch',
        'slice': 'slice', 'slices': 'slice',
      };
      if (unitMap.containsKey(potentialUnit)) {
        unit = unitMap[potentialUnit]!;
        remaining = parts.skip(1).join(' ');
      } else {
        unit = null;
      }
    }
  }

  return RecipeIngredient(
    quantity: quantity,
    unit: unit,
    name: remaining.trim(),
    raw: line.trim(),
  );
}

enum IngredientStock { inStock, low, missing }

/// Pantry matching for ingredients.
/// Normalizes by lowercasing and trimming. An item matches when the
/// item's normalized name contains the normalized ingredient name,
/// or the ingredient name contains the item's normalized name
/// (either direction, so 'rice' matches pantry 'Rice pasta (Brand)'
/// and 'brown rice' matches pantry 'Rice'). Return inStock when a
/// matching item has quantity > kPantryLowStockThreshold, low when
/// a matching item exists but all matches are low stock, missing
/// when nothing matches. Empty ingredient name -> missing.
IngredientStock ingredientStockFor(String ingredientName, List<PantryItem> items) {
  final ing = ingredientName.trim().toLowerCase();
  if (ing.isEmpty) return IngredientStock.missing;

  bool hasHighStock = false;
  bool hasAnyMatch = false;

  for (final item in items) {
    final itemName = item.name.trim().toLowerCase();
    final containsIng = itemName.contains(ing);
    final containsItem = ing.contains(itemName);
    if (containsIng || containsItem) {
      hasAnyMatch = true;
      if (item.quantity > kPantryLowStockThreshold) {
        hasHighStock = true;
      }
    }
  }

  if (!hasAnyMatch) return IngredientStock.missing;
  if (hasHighStock) return IngredientStock.inStock;
  return IngredientStock.low;
}