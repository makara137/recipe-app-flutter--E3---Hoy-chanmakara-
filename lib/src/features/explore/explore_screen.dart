import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../meals/domain/meal.dart';
import '../meals/presentation/meals_providers.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    final meals = _selectedCategory == null
        ? null
        : ref.watch(mealsByCategoryProvider(_selectedCategory!));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final c in list)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(c),
                            selected: _selectedCategory == c,
                            onSelected: (selected) {
                              setState(() {
                                _selectedCategory = selected ? c : null;
                              });
                            },
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _selectedCategory == null
                  ? const Center(
                      child: Text('Select a category to see meals'),
                    )
                  : meals!.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (err, _) =>
                          const Center(child: Text('Failed to load meals')),
                      data: (list) {
                        if (list.isEmpty) {
                          return const Center(child: Text('No meals found'));
                        }
                        return ListView.separated(
                          itemCount: list.length,
                          separatorBuilder: (_, __) =>
                              const Divider(height: 1, thickness: 0.4),
                          itemBuilder: (_, i) => _MealListTile(meal: list[i]),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MealListTile extends ConsumerWidget {
  const _MealListTile({required this.meal});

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
