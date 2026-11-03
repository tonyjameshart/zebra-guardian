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
