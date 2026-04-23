import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_providers.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/pantry/presentation/pantry_screen.dart';
import '../../features/recipes/presentation/recipe_detail_screen.dart';
import '../../features/recipes/presentation/recipes_screen.dart';
import '../../shared/widgets/main_scaffold.dart';

// Named routes
class AppRoutes {
  static const login = '/login';
  static const register = '/register';
  static const pantry = '/pantry';
  static const recipes = '/recipes';
  static const recipeDetail = '/recipes/:id';
}

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoutes.pantry,
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isAuthRoute = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register;

      if (!isLoggedIn && !isAuthRoute) return AppRoutes.login;
      if (isLoggedIn && isAuthRoute) return AppRoutes.pantry;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainScaffold(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.pantry,
            builder: (context, state) => const PantryScreen(),
          ),
          GoRoute(
            path: AppRoutes.recipes,
            builder: (context, state) => const RecipesScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.recipeDetail,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          final extra = state.extra as Map<String, dynamic>?;
          return RecipeDetailScreen(
            recipeId: int.parse(id),
            recipeTitle: extra?['title'] as String? ?? '',
            recipeImage: extra?['image'] as String? ?? '',
          );
        },
      ),
    ],
  );
});
