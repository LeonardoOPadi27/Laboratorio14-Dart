class SavedRecipe {
  const SavedRecipe({
    this.id,
    required this.apiId,
    required this.name,
    required this.category,
    required this.area,
    required this.imageUrl,
    required this.instructions,
    required this.ingredients,
    required this.servings,
    required this.rating,
    required this.notes,
    required this.createdAt,
  });

  final int? id;
  final String apiId;
  final String name;
  final String category;
  final String area;
  final String imageUrl;
  final String instructions;
  final String ingredients;
  final int servings;
  final int rating;
  final String notes;
  final DateTime createdAt;

  SavedRecipe copyWith({int? id, int? servings, int? rating, String? notes}) {
    return SavedRecipe(
      id: id ?? this.id,
      apiId: apiId,
      name: name,
      category: category,
      area: area,
      imageUrl: imageUrl,
      instructions: instructions,
      ingredients: ingredients,
      servings: servings ?? this.servings,
      rating: rating ?? this.rating,
      notes: notes ?? this.notes,
      createdAt: createdAt,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'api_id': apiId,
    'name': name,
    'category': category,
    'area': area,
    'image_url': imageUrl,
    'instructions': instructions,
    'ingredients': ingredients,
    'servings': servings,
    'rating': rating,
    'notes': notes,
    'created_at': createdAt.toIso8601String(),
  };

  factory SavedRecipe.fromMap(Map<String, Object?> map) => SavedRecipe(
    id: map['id'] as int?,
    apiId: map['api_id'] as String,
    name: map['name'] as String,
    category: map['category'] as String,
    area: map['area'] as String,
    imageUrl: map['image_url'] as String,
    instructions: map['instructions'] as String,
    ingredients: map['ingredients'] as String,
    servings: map['servings'] as int,
    rating: map['rating'] as int,
    notes: map['notes'] as String,
    createdAt: DateTime.parse(map['created_at'] as String),
  );
}
