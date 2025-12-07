import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/core/theme/app_theme.dart';
import 'src/features/onboarding/onboarding_screen.dart';
import 'src/features/shell/app_shell.dart';
import 'src/features/meals/presentation/meal_detail_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final isOnboardingDone = prefs.getBool('onboarding_completed') ?? false;

  runApp(
    ProviderScope(
      child: RecipeFinderApp(isOnboardingDone: isOnboardingDone),
    ),
  );
}

GoRouter _buildRouter({required bool isOnboardingDone}) {
  return GoRouter(
    initialLocation: isOnboardingDone ? '/' : '/onboarding',
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const AppShell(),
        routes: [
          GoRoute(
            path: 'meal/:id',
            builder: (context, state) {
              final id = state.pathParameters['id'] ?? '';
              return MealDetailScreen(mealId: id);
            },
          ),
        ],
      ),
    ],
  );
}

class RecipeFinderApp extends StatelessWidget {
  const RecipeFinderApp({super.key, required this.isOnboardingDone});

  final bool isOnboardingDone;

  @override
  Widget build(BuildContext context) {
    final router = _buildRouter(isOnboardingDone: isOnboardingDone);

    return MaterialApp.router(
      title: 'Recipe Finder',
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      routerConfig: router,
    );
  }
}

