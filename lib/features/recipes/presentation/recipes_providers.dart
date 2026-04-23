import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../pantry/presentation/pantry_providers.dart';
import '../data/recipe_repository.dart';
import '../domain/recipe.dart';

// ── Sort option ───────────────────────────────────────────────────────────────
enum RecipeSortOption { relevance, rating, time, missingIngredients }

final recipeSortProvider =
    StateProvider<RecipeSortOption>((ref) => RecipeSortOption.relevance);

// ── Fetch recipes based on current pantry ─────────────────────────────────────
final recipeSearchProvider =
    FutureProvider<List<RecipeSearchResult>>((ref) async {
  final pantryAsync = ref.watch(pantryStreamProvider);
  final ingredients = pantryAsync.valueOrNull ?? [];

  if (ingredients.isEmpty) return [];

  final names = ingredients.map((i) => i.name).toList();
  return ref.watch(recipeRepositoryProvider).findByIngredients(names);
});

// ── Sorted & split recipes ────────────────────────────────────────────────────
final sortedRecipesProvider =
    Provider<AsyncValue<_SplitRecipes>>((ref) {
  final recipesAsync = ref.watch(recipeSearchProvider);
  final sort = ref.watch(recipeSortProvider);

  return recipesAsync.whenData((recipes) {
    final canMake = recipes.where((r) => r.canMakeNow).toList();
    final almostThere =
        recipes.where((r) => r.almostThere).toList();

    _sortList(canMake, sort);
    _sortList(almostThere, sort);

    return _SplitRecipes(canMake: canMake, almostThere: almostThere);
  });
});

void _sortList(List<RecipeSearchResult> list, RecipeSortOption sort) {
  switch (sort) {
    case RecipeSortOption.rating:
      list.sort((a, b) =>
          (b.spoonacularScore ?? 0).compareTo(a.spoonacularScore ?? 0));
    case RecipeSortOption.missingIngredients:
      list.sort(
          (a, b) => a.missedIngredientCount.compareTo(b.missedIngredientCount));
    case RecipeSortOption.relevance:
    case RecipeSortOption.time:
      // Time requires full detail fetch; for now fall through to default order
      break;
  }
}

class _SplitRecipes {
  final List<RecipeSearchResult> canMake;
  final List<RecipeSearchResult> almostThere;

  const _SplitRecipes({
    required this.canMake,
    required this.almostThere,
  });
}

// ── Recipe detail ─────────────────────────────────────────────────────────────
final recipeDetailProvider =
    FutureProvider.family<RecipeDetail, int>((ref, id) {
  return ref.watch(recipeRepositoryProvider).getDetail(id);
});

// ── Favourites stream ─────────────────────────────────────────────────────────
final favoritesStreamProvider = StreamProvider<List<SavedRecipe>>((ref) {
  return ref.watch(recipeRepositoryProvider).watchFavorites();
});

// ── Is favourited check ───────────────────────────────────────────────────────
final isFavoriteProvider =
    FutureProvider.family<bool, int>((ref, recipeId) {
  // Refresh when the favorites list changes
  ref.watch(favoritesStreamProvider);
  return ref.watch(recipeRepositoryProvider).isFavorite(recipeId);
});

// ── Favourite actions ─────────────────────────────────────────────────────────
final favoriteNotifierProvider =
    AsyncNotifierProvider<FavoriteNotifier, void>(FavoriteNotifier.new);

class FavoriteNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> toggle({
    required int id,
    required String title,
    required String image,
    required bool currentlyFavorited,
  }) async {
    final repo = ref.read(recipeRepositoryProvider);
    if (currentlyFavorited) {
      await repo.removeFavorite(id);
    } else {
      await repo.saveFavorite(SavedRecipe(
        id: id,
        title: title,
        image: image,
        savedAt: DateTime.now(),
      ));
    }
    // Invalidate the family provider for this id
    ref.invalidate(isFavoriteProvider(id));
  }
}
