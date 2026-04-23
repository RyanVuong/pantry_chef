import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_router.dart';
import '../domain/recipe.dart';
import 'recipes_providers.dart';

class RecipesScreen extends ConsumerWidget {
  const RecipesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sortedAsync = ref.watch(sortedRecipesProvider);
    final sort = ref.watch(recipeSortProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Recipes'),
          actions: [
            _SortMenu(
              current: sort,
              onSelected: (s) =>
                  ref.read(recipeSortProvider.notifier).state = s,
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Can Make'),
              Tab(text: 'Almost There'),
              Tab(text: 'Favorites'),
            ],
          ),
        ),
        body: sortedAsync.when(
          loading: () =>
              const Center(child: CircularProgressIndicator()),
          error: (e, _) => _ErrorView(
            message: e.toString(),
            onRetry: () => ref.invalidate(recipeSearchProvider),
          ),
          data: (split) => TabBarView(
            children: [
              _RecipeList(
                recipes: split.canMake,
                emptyMessage: 'No recipes match your pantry yet.\n'
                    'Try adding more ingredients!',
                emptyIcon: Icons.restaurant_outlined,
              ),
              _RecipeList(
                recipes: split.almostThere,
                emptyMessage: 'No near-match recipes found.\n'
                    'Add more ingredients to your pantry.',
                emptyIcon: Icons.egg_outlined,
                showMissingBadge: true,
              ),
              const _FavoritesTab(),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Sort menu ─────────────────────────────────────────────────────────────────
class _SortMenu extends StatelessWidget {
  final RecipeSortOption current;
  final ValueChanged<RecipeSortOption> onSelected;

  const _SortMenu({required this.current, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<RecipeSortOption>(
      icon: const Icon(Icons.sort),
      tooltip: 'Sort recipes',
      initialValue: current,
      onSelected: onSelected,
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: RecipeSortOption.relevance,
          child: Text('Relevance'),
        ),
        PopupMenuItem(
          value: RecipeSortOption.rating,
          child: Text('Rating'),
        ),
        PopupMenuItem(
          value: RecipeSortOption.missingIngredients,
          child: Text('Missing ingredients'),
        ),
      ],
    );
  }
}

// ── Recipe list ───────────────────────────────────────────────────────────────
class _RecipeList extends ConsumerWidget {
  final List<RecipeSearchResult> recipes;
  final String emptyMessage;
  final IconData emptyIcon;
  final bool showMissingBadge;

  const _RecipeList({
    required this.recipes,
    required this.emptyMessage,
    required this.emptyIcon,
    this.showMissingBadge = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (recipes.isEmpty) {
      return _EmptyState(message: emptyMessage, icon: emptyIcon);
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: recipes.length,
      itemBuilder: (context, index) => RecipeCard(
        recipe: recipes[index],
        showMissingBadge: showMissingBadge,
      ),
    );
  }
}

// ── Recipe card ───────────────────────────────────────────────────────────────
class RecipeCard extends ConsumerWidget {
  final RecipeSearchResult recipe;
  final bool showMissingBadge;

  const RecipeCard({
    super.key,
    required this.recipe,
    this.showMissingBadge = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavAsync = ref.watch(isFavoriteProvider(recipe.id));
    final isFav = isFavAsync.valueOrNull ?? false;
    final cs = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(
          '/recipes/${recipe.id}',
          extra: {'title': recipe.title, 'image': recipe.image},
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Image ──────────────────────────────────────────────────
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: CachedNetworkImage(
                    imageUrl: recipe.image,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      color: cs.surfaceContainerHighest,
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    errorWidget: (_, __, ___) => Container(
                      color: cs.surfaceContainerHighest,
                      child: Icon(Icons.restaurant,
                          size: 48, color: cs.outlineVariant),
                    ),
                  ),
                ),
                // Favourite button
                Positioned(
                  top: 8,
                  right: 8,
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: cs.surface.withOpacity(0.85),
                    child: IconButton(
                      icon: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        size: 18,
                        color: isFav ? Colors.red : cs.onSurface,
                      ),
                      padding: EdgeInsets.zero,
                      onPressed: () => ref
                          .read(favoriteNotifierProvider.notifier)
                          .toggle(
                            id: recipe.id,
                            title: recipe.title,
                            image: recipe.image,
                            currentlyFavorited: isFav,
                          ),
                    ),
                  ),
                ),
                // Missing badge
                if (showMissingBadge && recipe.missedIngredientCount > 0)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: cs.errorContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Missing ${recipe.missedIngredientCount}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: cs.onErrorContainer,
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            // ── Info ────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _IngredientBadge(
                        icon: Icons.check_circle_outline,
                        label:
                            '${recipe.usedIngredientCount} have',
                        color: cs.primary,
                      ),
                      const SizedBox(width: 8),
                      if (recipe.missedIngredientCount > 0)
                        _IngredientBadge(
                          icon: Icons.remove_circle_outline,
                          label:
                              '${recipe.missedIngredientCount} missing',
                          color: cs.error,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IngredientBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _IngredientBadge({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// ── Favorites tab ─────────────────────────────────────────────────────────────
class _FavoritesTab extends ConsumerWidget {
  const _FavoritesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favsAsync = ref.watch(favoritesStreamProvider);

    return favsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (favs) {
        if (favs.isEmpty) {
          return const _EmptyState(
            message:
                'No saved recipes yet.\nTap the heart on any recipe to save it.',
            icon: Icons.favorite_border,
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 80),
          itemCount: favs.length,
          itemBuilder: (context, index) {
            final r = favs[index];
            return Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: r.image,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                  ),
                ),
                title: Text(r.title,
                    maxLines: 2, overflow: TextOverflow.ellipsis),
                trailing: IconButton(
                  icon: const Icon(Icons.favorite, color: Colors.red),
                  onPressed: () => ref
                      .read(favoriteNotifierProvider.notifier)
                      .toggle(
                        id: r.id,
                        title: r.title,
                        image: r.image,
                        currentlyFavorited: true,
                      ),
                ),
                onTap: () => context.push(
                  '/recipes/${r.id}',
                  extra: {'title': r.title, 'image': r.image},
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final String message;
  final IconData icon;

  const _EmptyState({required this.message, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: 64,
                color: Theme.of(context).colorScheme.outlineVariant),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Error view ────────────────────────────────────────────────────────────────
class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline,
                size: 56,
                color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 16),
            Text(
              'Could not load recipes',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 12),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
