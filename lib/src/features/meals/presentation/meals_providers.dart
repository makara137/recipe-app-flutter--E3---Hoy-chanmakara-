import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/network/api_client.dart';
import '../../meals/data/meals_repository.dart';
import '../../meals/domain/meal.dart';

/// Low-level dependencies
final httpClientProvider = Provider<http.Client>(
  (ref) => http.Client(),
);

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(ref.read(httpClientProvider)),
);

final mealsRepositoryProvider = Provider<MealsRepository>(
  (ref) => MealsRepository(ref.read(apiClientProvider)),
);

/// Home screen data
final popularMealsProvider = FutureProvider<List<Meal>>((ref) async {
  final repo = ref.read(mealsRepositoryProvider);
  return repo.getPopularMeals();
});

final randomMealProvider = FutureProvider<Meal?>((ref) async {
  final repo = ref.read(mealsRepositoryProvider);
  return repo.getRandomMeal();
});

final categoriesProvider = FutureProvider<List<String>>((ref) async {
  final repo = ref.read(mealsRepositoryProvider);
  return repo.getCategories();
});

final areasProvider = FutureProvider<List<String>>((ref) async {
  final repo = ref.read(mealsRepositoryProvider);
  return repo.getAreas();
});

/// Explore / filter
final mealsByCategoryProvider =
    FutureProvider.family<List<Meal>, String>((ref, category) async {
  final repo = ref.read(mealsRepositoryProvider);
  return repo.getMealsByCategory(category);
});

final mealsByAreaProvider =
    FutureProvider.family<List<Meal>, String>((ref, area) async {
  final repo = ref.read(mealsRepositoryProvider);
  return repo.getMealsByArea(area);
});

/// Detail
final mealDetailProvider =
    FutureProvider.family<Meal?, String>((ref, id) async {
  final repo = ref.read(mealsRepositoryProvider);
  return repo.getMealById(id);
});

/// Favourites (local, using SharedPreferences)

class FavouritesNotifier extends StateNotifier<Set<String>> {
  FavouritesNotifier() : super(<String>{}) {
    _load();
  }

  static const _storageKey = 'favourite_meal_ids';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_storageKey) ?? <String>[];
    state = list.toSet();
  }

  Future<void> toggle(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final updated = Set<String>.from(state);
    if (updated.contains(id)) {
      updated.remove(id);
    } else {
      updated.add(id);
    }
    state = updated;
    await prefs.setStringList(_storageKey, state.toList());
  }

  bool isFavourite(String id) => state.contains(id);
}

/// Exposes the set of favourite meal IDs.
final favouritesProvider =
    StateNotifierProvider<FavouritesNotifier, Set<String>>(
  (ref) => FavouritesNotifier(),
);

/// Resolves favourite IDs into full `Meal` objects.
final favouriteMealsProvider = FutureProvider<List<Meal>>((ref) async {
  final ids = ref.watch(favouritesProvider);
  if (ids.isEmpty) return [];
  final repo = ref.read(mealsRepositoryProvider);
  final meals = await Future.wait(ids.map(repo.getMealById));
  return meals.whereType<Meal>().toList();
});



