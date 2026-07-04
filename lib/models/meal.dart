class Meal {
  const Meal({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.instructions,
    required this.imageUrl,
    required this.ingredients,
  });

  final String id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final String imageUrl;
  final List<String> ingredients;

  factory Meal.fromJson(Map<String, dynamic> json) {
    final ingredients = <String>[];
    for (var index = 1; index <= 20; index++) {
      final ingredient = (json['strIngredient$index'] ?? '').toString().trim();
      final measure = (json['strMeasure$index'] ?? '').toString().trim();
      if (ingredient.isNotEmpty) {
        ingredients.add(measure.isEmpty ? ingredient : '$measure $ingredient');
      }
    }

    return Meal(
      id: (json['idMeal'] ?? '').toString(),
      name: (json['strMeal'] ?? 'Receta sin nombre').toString(),
      category: (json['strCategory'] ?? 'General').toString(),
      area: (json['strArea'] ?? 'Internacional').toString(),
      instructions: (json['strInstructions'] ?? '').toString(),
      imageUrl: (json['strMealThumb'] ?? '').toString(),
      ingredients: ingredients,
    );
  }
}
