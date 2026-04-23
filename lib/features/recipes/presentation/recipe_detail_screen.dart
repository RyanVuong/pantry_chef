import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_constants.dart';
import '../domain/recipe.dart';
import 'recipes_providers.dart';

class RecipeDetailScreen extends ConsumerWidget {
  final int recipeId;
  final String recipeTitle;
  final String recipeImage;

  const RecipeDetailScreen({
    super.key,
    required this.recipeId,
    required this.recipeTitle,
    required this.recipeImage,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(recipeDetailProvider(recipeId));
    final isFavAsync = ref.watch(isFavoriteProvider(recipeId));
    final isFav = isFavAsync.valueOrNull ?? false;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Hero image + title ─────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            actions: [
              IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.red : null,
                ),
                onPressed: () =>
                    ref.read(favoriteNotifierProvider.notifier).toggle(
                          id: recipeId,
                          title: recipeTitle,
                          image: recipeImage,
                          currentlyFavorited: isFav,
                        ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                recipeTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: recipeImage,
                    fit: BoxFit.cover,
                  ),
                  // Gradient so title is readable
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black54],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Detail body ────────────────────────────────────────────────
          detailAsync.when(
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => SliverFillRemaining(
              child: Center(child: Text('Error loading recipe: $e')),
            ),
            data: (detail) => SliverToBoxAdapter(
              child: _DetailBody(detail: detail),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Detail body ───────────────────────────────────────────────────────────────
class _DetailBody extends StatelessWidget {
  final RecipeDetail detail;

  const _DetailBody({required this.detail});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Quick stats ───────────────────────────────────────────────
          _QuickStats(detail: detail),
          const SizedBox(height: 16),

          // ── Dietary tags ──────────────────────────────────────────────
          _DietaryTags(detail: detail),
          if (detail.vegetarian ||
              detail.vegan ||
              detail.glutenFree ||
              detail.dairyFree)
            const SizedBox(height: 16),

          // ── Ingredients ───────────────────────────────────────────────
          _Section(
            title: 'Ingredients',
            child: Column(
              children: detail.extendedIngredients
                  .map((ing) => _IngredientRow(ingredient: ing))
                  .toList(),
            ),
          ),
          const SizedBox(height: 24),

          // ── Buy missing on Amazon ─────────────────────────────────────
          _AmazonSection(ingredients: detail.extendedIngredients),
          const SizedBox(height: 24),

          // ── Instructions ──────────────────────────────────────────────
          if (detail.analyzedInstructions.isNotEmpty)
            _Section(
              title: 'Instructions',
              child: _InstructionsList(
                  instructions: detail.analyzedInstructions),
            ),

          // ── Source link ────────────────────────────────────────────────
          if (detail.sourceUrl != null && detail.sourceName != null) ...[
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => _launch(detail.sourceUrl!),
              icon: const Icon(Icons.open_in_new, size: 16),
              label: Text('View original on ${detail.sourceName}'),
            ),
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) launchUrl(uri);
  }
}

// ── Quick stats row ───────────────────────────────────────────────────────────
class _QuickStats extends StatelessWidget {
  final RecipeDetail detail;

  const _QuickStats({required this.detail});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _Stat(
            icon: Icons.timer_outlined,
            label: '${detail.readyInMinutes} min',
            sublabel: 'Ready in',
          ),
          _Stat(
            icon: Icons.people_outline,
            label: '${detail.servings}',
            sublabel: 'Servings',
          ),
          _Stat(
            icon: Icons.star_outline,
            label: detail.spoonacularScore != null
                ? '${(detail.spoonacularScore! / 20).toStringAsFixed(1)}/5'
                : 'N/A',
            sublabel: 'Rating',
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sublabel;

  const _Stat({
    required this.icon,
    required this.label,
    required this.sublabel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 4),
        Text(label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        Text(sublabel,
            style: TextStyle(
                fontSize: 11,
                color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ],
    );
  }
}

// ── Dietary tags ──────────────────────────────────────────────────────────────
class _DietaryTags extends StatelessWidget {
  final RecipeDetail detail;

  const _DietaryTags({required this.detail});

  @override
  Widget build(BuildContext context) {
    final tags = [
      if (detail.vegan) ('Vegan', Colors.green),
      if (!detail.vegan && detail.vegetarian) ('Vegetarian', Colors.lightGreen),
      if (detail.glutenFree) ('Gluten-Free', Colors.orange),
      if (detail.dairyFree) ('Dairy-Free', Colors.blue),
    ];

    if (tags.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 8,
      children: tags
          .map((t) => Chip(
                label: Text(t.$1,
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.bold)),
                backgroundColor: t.$2.withOpacity(0.15),
                side: BorderSide(color: t.$2.withOpacity(0.4)),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ))
          .toList(),
    );
  }
}

// ── Ingredient row ────────────────────────────────────────────────────────────
class _IngredientRow extends StatelessWidget {
  final ExtendedIngredient ingredient;

  const _IngredientRow({required this.ingredient});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          const Icon(Icons.fiber_manual_record, size: 8),
          const SizedBox(width: 8),
          Expanded(child: Text(ingredient.original)),
        ],
      ),
    );
  }
}

// ── Amazon section ────────────────────────────────────────────────────────────
class _AmazonSection extends StatelessWidget {
  final List<ExtendedIngredient> ingredients;

  const _AmazonSection({required this.ingredients});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFFFFF3E0), // Amazon-ish warm tint
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.shopping_cart_outlined, color: Color(0xFFFF9900)),
                const SizedBox(width: 8),
                Text(
                  'Shop ingredients on Amazon',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...ingredients.take(5).map(
                  (ing) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: InkWell(
                      onTap: () => _openAmazon(ing.name),
                      child: Row(
                        children: [
                          const Icon(Icons.chevron_right,
                              size: 16, color: Color(0xFFFF9900)),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              ing.name,
                              style: const TextStyle(
                                color: Color(0xFF0066C0),
                                decoration: TextDecoration.underline,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            const SizedBox(height: 4),
            const Text(
              '* As an Amazon Associate we earn from qualifying purchases.',
              style: TextStyle(fontSize: 10, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  void _openAmazon(String ingredient) async {
    final query = Uri.encodeComponent('$ingredient food');
    final url =
        'https://www.amazon.com/s?k=$query&tag=${AppConstants.amazonAssociateTag}';
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

// ── Instructions list ─────────────────────────────────────────────────────────
class _InstructionsList extends StatelessWidget {
  final List<AnalyzedInstruction> instructions;

  const _InstructionsList({required this.instructions});

  @override
  Widget build(BuildContext context) {
    final steps = instructions.expand((i) => i.steps).toList();
    return Column(
      children: steps
          .map(
            (step) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${step.number}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Theme.of(context)
                              .colorScheme
                              .onPrimaryContainer,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(step.step),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

// ── Generic section wrapper ───────────────────────────────────────────────────
class _Section extends StatelessWidget {
  final String title;
  final Widget child;

  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const Divider(height: 16),
        child,
      ],
    );
  }
}
