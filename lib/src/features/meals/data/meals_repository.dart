import '../../../core/network/api_client.dart';
import '../domain/meal.dart';

class MealsRepository {
  MealsRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<Meal>> getPopularMeals() async {
    final raw = await _apiClient.getPopularMeals();
    return raw.map(Meal.fromJson).toList();
  }

  Future<Meal?> getRandomMeal() async {
    final raw = await _apiClient.getRandomMeal();
    if (raw == null) return null;
    return Meal.fromJson(raw);
  }

  Future<List<Meal>> getMealsByCategory(String category) async {
    final raw = await _apiClient.getMealsByCategory(category);
    return raw.map(Meal.fromJson).toList();
  }

  Future<List<Meal>> getMealsByArea(String area) async {
    final raw = await _apiClient.getMealsByArea(area);
    return raw.map(Meal.fromJson).toList();
  }

  Future<Meal?> getMealById(String id) async {
    final raw = await _apiClient.getMealById(id);
    if (raw == null) return null;
    return Meal.fromJson(raw);
  }

  Future<List<String>> getCategories() async {
    final list = await _apiClient.getCategories();
    list.sort();
    return list;
  }

  Future<List<String>> getAreas() async {
    final list = await _apiClient.getAreas();
    list.sort();
    return list;
  }
}



