class Meal {
  final String id;
  final String name;
  final String? category;
  final String? area;
  final String? instructions;
  final String? thumbnail;
  final List<String> ingredients;

  const Meal({
    required this.id,
    required this.name,
    this.category,
    this.area,
    this.instructions,
    this.thumbnail,
    this.ingredients = const [],
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    // TheMealDB uses `idMeal`, `strMeal`, etc.
    return Meal(
      id: json['idMeal']?.toString() ??
          json['id']?.toString() ??
          json['id_meal']?.toString() ??
          '',
      name: json['strMeal'] as String? ?? json['name'] as String? ?? '',
      category: json['strCategory'] as String?,
      area: json['strArea'] as String?,
      instructions: json['strInstructions'] as String?,
      thumbnail: json['strMealThumb'] as String? ?? json['thumbnail'] as String?,
      ingredients: _extractIngredients(json),
    );
  }

  static List<String> _extractIngredients(Map<String, dynamic> json) {
    final result = <String>[];
    for (var i = 1; i <= 20; i++) {
      final ing = json['strIngredient$i'] as String?;
      final measure = json['strMeasure$i'] as String?;
      if (ing == null || ing.trim().isEmpty) continue;
      final text =
          measure != null && measure.trim().isNotEmpty ? '$measure $ing' : ing;
      result.add(text.trim());
    }
    return result;
  }
}


