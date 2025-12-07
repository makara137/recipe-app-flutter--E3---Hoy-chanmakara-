import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../meals/domain/meal.dart';
import '../meals/presentation/meals_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final popularMeals = ref.watch(popularMealsProvider);
    final randomMeal = ref.watch(randomMealProvider);
    final categories = ref.watch(categoriesProvider);
    final areas = ref.watch(areasProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(popularMealsProvider);
          ref.invalidate(randomMealProvider);
          ref.invalidate(categoriesProvider);
          ref.invalidate(areasProvider);
          await Future.wait([
            ref.read(popularMealsProvider.future),
            ref.read(randomMealProvider.future),
            ref.read(categoriesProvider.future),
            ref.read(areasProvider.future),
          ]);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Random suggestion',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              randomMeal.when(
                loading: () =>
                    const SizedBox(height: 140, child: Center(child: CircularProgressIndicator())),
                error: (err, _) => SizedBox(
                  height: 140,
                  child: Center(child: Text('Could not load random meal')),
                ),
                data: (meal) {
                  if (meal == null) {
                    return const Text('No random meal available');
                  }
                  return _RandomMealCard(meal: meal);
                },
              ),
              const SizedBox(height: 24),
              Text(
                'Popular meals',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 220,
                child: popularMeals.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(
                    child: Text('Failed to load meals'),
                  ),
                  data: (meals) {
                    if (meals.isEmpty) {
                      return const Center(child: Text('No meals found'));
                    }
                    return ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: meals.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) => _MealCard(meal: meals[i]),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Categories',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              categories.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => const Text('Could not load categories'),
                data: (list) {
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: list
                        .take(12)
                        .map(
                          (c) => Chip(
                            label: Text(c),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
              const SizedBox(height: 24),
              Text(
                'Areas',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              areas.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => const Text('Could not load areas'),
                data: (list) {
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: list
                        .take(12)
                        .map(
                          (a) => Chip(
                            label: Text(a),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RandomMealCard extends ConsumerWidget {
  const _RandomMealCard({required this.meal});

  final Meal meal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favourites = ref.watch(favouritesProvider);
    final isFav = favourites.contains(meal.id);

    return InkWell(
      onTap: () => context.push('/meal/${meal.id}'),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      meal.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${meal.category ?? ''}${meal.category != null && meal.area != null ? ' · ' : ''}${meal.area ?? ''}',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => ref
                    .read(favouritesProvider.notifier)
                    .toggle(meal.id),
                icon: Icon(
                  isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFav ? Colors.red : null,
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class _MealCard extends ConsumerWidget {
  const _MealCard({required this.meal});

  final Meal meal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favourites = ref.watch(favouritesProvider);
    final isFav = favourites.contains(meal.id);

    return SizedBox(
      width: 160,
      child: InkWell(
        onTap: () => context.push('/meal/${meal.id}'),
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (meal.thumbnail != null)
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Image.network(
                    meal.thumbnail!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        const Center(child: Icon(Icons.broken_image_outlined)),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            meal.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () => ref
                              .read(favouritesProvider.notifier)
                              .toggle(meal.id),
                          icon: Icon(
                            isFav
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 20,
                            color: isFav ? Colors.red : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      meal.category ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
