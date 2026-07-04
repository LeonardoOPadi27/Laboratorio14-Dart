import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/meal.dart';

class MealApiService {
  MealApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<List<Meal>> searchMeals(String query) async {
    final cleanQuery = query.trim();
    final uri = Uri.parse('$_baseUrl/search.php').replace(
      queryParameters: {'s': cleanQuery.isEmpty ? 'chicken' : cleanQuery},
    );
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw Exception('No se pudieron cargar las recetas.');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final meals = body['meals'] as List<dynamic>? ?? const [];
    return meals
        .map((item) => Meal.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<Meal>> mealsByCategory(String category) async {
    final uri = Uri.parse(
      '$_baseUrl/filter.php',
    ).replace(queryParameters: {'c': category});
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw Exception('No se pudo abrir esta categoría.');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final summaries = body['meals'] as List<dynamic>? ?? const [];
    final limited = summaries.take(12);
    return Future.wait(
      limited.map(
        (item) => mealById((item as Map<String, dynamic>)['idMeal'].toString()),
      ),
    );
  }

  Future<Meal> mealById(String id) async {
    final uri = Uri.parse(
      '$_baseUrl/lookup.php',
    ).replace(queryParameters: {'i': id});
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) throw Exception('Receta no disponible.');
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final meals = body['meals'] as List<dynamic>? ?? const [];
    if (meals.isEmpty) throw Exception('Receta no encontrada.');
    return Meal.fromJson(meals.first as Map<String, dynamic>);
  }

  void dispose() => _client.close();
}
