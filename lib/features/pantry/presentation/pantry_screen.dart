import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../domain/ingredient.dart';
import 'add_ingredient_sheet.dart';
import 'pantry_providers.dart';

class PantryScreen extends ConsumerWidget {
  const PantryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupedAsync = ref.watch(groupedPantryProvider);
    final selectedCategory = ref.watch(pantryCategoryFilterProvider);
    final searchQuery = ref.watch(pantrySearchQueryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Pantry'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearch(context, ref),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: _CategoryFilterBar(selectedCategory: selectedCategory),
        ),
      ),
      body: groupedAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (grouped) {
          if (grouped.isEmpty) {
            return _EmptyPantry(onAdd: () => _openAddSheet(context, ref));
          }
          return RefreshIndicator(
            onRefresh: () async =>
                ref.invalidate(pantryStreamProvider),
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 96),
              itemCount: grouped.length,
              itemBuilder: (context, index) {
                final category = grouped.keys.elementAt(index);
                final items = grouped[category]!;
                return _CategorySection(
                  category: category,
                  ingredients: items,
                  onRemove: (id) =>
                      ref.read(pantryNotifierProvider.notifier).remove(id),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddSheet(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Add ingredient'),
      ),
    );
  }

  void _openAddSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const AddIngredientSheet(),
    );
  }

  void _showSearch(BuildContext context, WidgetRef ref) {
    showSearch(
      context: context,
      delegate: _IngredientSearchDelegate(ref),
    );
  }
}

// ── Category filter chip bar ──────────────────────────────────────────────────
class _CategoryFilterBar extends ConsumerWidget {
  final String? selectedCategory;

  const _CategoryFilterBar({required this.selectedCategory});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = AppConstants.commonIngredients.keys.toList();
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          _FilterChip(
            label: 'All',
            selected: selectedCategory == null,
            onTap: () =>
                ref.read(pantryCategoryFilterProvider.notifier).state = null,
          ),
          ...categories.map((cat) => _FilterChip(
                label: cat,
                selected: selectedCategory == cat,
                onTap: () =>
                    ref.read(pantryCategoryFilterProvider.notifier).state = cat,
              )),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
      ),
    );
  }
}

// ── Category section ──────────────────────────────────────────────────────────
class _CategorySection extends StatelessWidget {
  final String category;
  final List<Ingredient> ingredients;
  final void Function(String id) onRemove;

  const _CategorySection({
    required this.category,
    required this.ingredients,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
          child: Text(
            category,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
          ),
        ),
        ...ingredients.map((ing) => _IngredientTile(
              ingredient: ing,
              onRemove: () => onRemove(ing.id),
            )),
      ],
    );
  }
}

// ── Ingredient tile ───────────────────────────────────────────────────────────
class _IngredientTile extends StatelessWidget {
  final Ingredient ingredient;
  final VoidCallback onRemove;

  const _IngredientTile({
    required this.ingredient,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        radius: 18,
        backgroundColor:
            Theme.of(context).colorScheme.secondaryContainer,
        child: Text(
          ingredient.name.isNotEmpty
              ? ingredient.name[0].toUpperCase()
              : '?',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSecondaryContainer,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
      title: Text(ingredient.name),
      subtitle: Text(
        ingredient.category,
        style: TextStyle(
          fontSize: 12,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline, size: 20),
        onPressed: onRemove,
        tooltip: 'Remove',
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────
class _EmptyPantry extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyPantry({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.kitchen_outlined,
            size: 80,
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'Your pantry is empty',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Add ingredients to get recipe suggestions',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add your first ingredient'),
          ),
        ],
      ),
    );
  }
}

// ── Search delegate ───────────────────────────────────────────────────────────
class _IngredientSearchDelegate extends SearchDelegate<String> {
  final WidgetRef ref;

  _IngredientSearchDelegate(this.ref);

  @override
  List<Widget> buildActions(BuildContext context) => [
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            query = '';
            ref.read(pantrySearchQueryProvider.notifier).state = '';
          },
        )
      ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () {
          ref.read(pantrySearchQueryProvider.notifier).state = '';
          close(context, '');
        },
      );

  @override
  Widget buildResults(BuildContext context) {
    ref.read(pantrySearchQueryProvider.notifier).state = query;
    return _buildList(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    ref.read(pantrySearchQueryProvider.notifier).state = query;
    return _buildList(context);
  }

  Widget _buildList(BuildContext context) {
    final pantryAsync = ref.watch(filteredPantryProvider);
    return pantryAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (items) => ListView.builder(
        itemCount: items.length,
        itemBuilder: (_, i) => ListTile(
          title: Text(items[i].name),
          subtitle: Text(items[i].category),
        ),
      ),
    );
  }
}
