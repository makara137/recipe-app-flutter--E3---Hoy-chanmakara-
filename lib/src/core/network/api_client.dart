import 'dart:convert';

import 'package:http/http.dart' as http;

/// Thin wrapper around TheMealDB public API.
///
/// Base URL: https://www.themealdb.com/api/json/v1/1/
class ApiClient {
  ApiClient(this._client);

  static const _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  final http.Client _client;

  Future<List<Map<String, dynamic>>> _getMealsList(Uri uri) async {
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Failed to load meals (${response.statusCode})');
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final meals = decoded['meals'] as List<dynamic>?;
    if (meals == null) return [];
    return meals.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>?> _getSingleMeal(Uri uri) async {
    final list = await _getMealsList(uri);
    if (list.isEmpty) return null;
    return list.first;
  }

  /// Popular meals -> use randomselection endpoint as a stand‑in.
  Future<List<Map<String, dynamic>>> getPopularMeals() async {
    final uri = Uri.parse('$_baseUrl/randomselection.php');
    return _getMealsList(uri);
  }

  /// A single random meal.
  Future<Map<String, dynamic>?> getRandomMeal() async {
    final uri = Uri.parse('$_baseUrl/random.php');
    return _getSingleMeal(uri);
  }

  /// Meals filtered by category (returns lightweight meal objects).
  Future<List<Map<String, dynamic>>> getMealsByCategory(String category) async {
    final uri = Uri.parse('$_baseUrl/filter.php?c=$category');
    return _getMealsList(uri);
  }

  /// Meals filtered by area (returns lightweight meal objects).
  Future<List<Map<String, dynamic>>> getMealsByArea(String area) async {
    final uri = Uri.parse('$_baseUrl/filter.php?a=$area');
    return _getMealsList(uri);
  }

  /// Full meal details by id.
  Future<Map<String, dynamic>?> getMealById(String id) async {
    final uri = Uri.parse('$_baseUrl/lookup.php?i=$id');
    return _getSingleMeal(uri);
  }

  /// All categories (returns objects with `strCategory`).
  Future<List<String>> getCategories() async {
    final uri = Uri.parse('$_baseUrl/list.php?c=list');
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Failed to load categories');
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final list = decoded['meals'] as List<dynamic>? ?? [];
    return list
        .map((e) => (e as Map<String, dynamic>)['strCategory'] as String?)
        .whereType<String>()
        .toList();
  }

  /// All areas (returns objects with `strArea`).
  Future<List<String>> getAreas() async {
    final uri = Uri.parse('$_baseUrl/list.php?a=list');
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Failed to load areas');
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final list = decoded['meals'] as List<dynamic>? ?? [];
    return list
        .map((e) => (e as Map<String, dynamic>)['strArea'] as String?)
        .whereType<String>()
        .toList();
  }
}



