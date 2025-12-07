import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../meals/domain/meal.dart';
import '../meals/presentation/meals_providers.dart';

class FavouritesScreen extends ConsumerWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favMeals = ref.watch(favouriteMealsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favourites'),
      ),
      body: favMeals.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) =>
            const Center(child: Text('Failed to load favourites')),
        data: (meals) {
          if (meals.isEmpty) {
            return const Center(
              child: Text('No favourites yet. Add some from meal detail.'),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: meals.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) => _FavouriteTile(meal: meals[i]),
          );
        },
      ),
    );
  }
}

class _FavouriteTile extends ConsumerWidget {
  const _FavouriteTile({required this.meal});

  final Meal meal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favourites = ref.watch(favouritesProvider);
    final isFav = favourites.contains(meal.id);

    return ListTile(
      onTap: () => context.push('/meal/${meal.id}'),
      leading: meal.thumbnail != null
          ? ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                meal.thumbnail!,
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.broken_image_outlined),
              ),
            )
          : const Icon(Icons.restaurant_menu_rounded),
      title: Text(
        meal.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        meal.category ?? '',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: IconButton(
        onPressed: () =>
            ref.read(favouritesProvider.notifier).toggle(meal.id),
        icon: Icon(
          isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: isFav ? Colors.red : null,
        ),
      ),
    );
  }
}


