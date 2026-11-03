/// A saved recipe: typed in by hand, or imported from a cookbook or
/// magazine photo and then reviewed. Ingredients and steps are
/// plain line lists, in reading order, so what the user sees is
/// exactly what was on the page after their edits.
class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.ingredients,
    required this.steps,
    required this.createdAt,
    this.source = '',
    this.notes = '',
  });

  final String id;
  final String title;

  /// Where it came from: "Grandma's cookbook", "Magazine photo",
  /// or '' when the user did not say.
  final String source;

  final List<String> ingredients;
  final List<String> steps;

  /// Serves/yield lines and anything else worth keeping that is
  /// neither an ingredient nor a step.
  final String notes;

  final DateTime createdAt;

  Recipe copyWith({
    String? title,
    String? source,
    List<String>? ingredients,
    List<String>? steps,
    String? notes,
  }) =>
      Recipe(
        id: id,
        title: title ?? this.title,
        source: source ?? this.source,
        ingredients: ingredients ?? this.ingredients,
        steps: steps ?? this.steps,
        notes: notes ?? this.notes,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'source': source,
        'ingredients': ingredients,
        'steps': steps,
        'notes': notes,
        'createdAt': createdAt.toUtc().toIso8601String(),
      };

  factory Recipe.fromJson(Map<String, dynamic> json) => Recipe(
        id: json['id'] as String,
        title: json['title'] as String,
        source: (json['source'] as String?) ?? '',
        ingredients: [
          for (final raw in (json['ingredients'] as List?) ?? const [])
            raw as String,
        ],
        steps: [
          for (final raw in (json['steps'] as List?) ?? const []) raw as String,
        ],
        notes: (json['notes'] as String?) ?? '',
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
