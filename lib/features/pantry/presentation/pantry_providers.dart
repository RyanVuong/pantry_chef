import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../data/pantry_repository.dart';
import '../domain/ingredient.dart';
import '../../../core/constants/app_constants.dart';

// ── Live pantry stream ────────────────────────────────────────────────────────
final pantryStreamProvider = StreamProvider<List<Ingredient>>((ref) {
  return ref.watch(pantryRepositoryProvider).watchPantry();
});

// ── Category filter ───────────────────────────────────────────────────────────
final pantryCategoryFilterProvider = StateProvider<String?>((ref) => null);

// ── Pantry search query ───────────────────────────────────────────────────────
final pantrySearchQueryProvider = StateProvider<String>((ref) => '');

// ── Filtered pantry ───────────────────────────────────────────────────────────
final filteredPantryProvider = Provider<AsyncValue<List<Ingredient>>>((ref) {
  final pantryAsync = ref.watch(pantryStreamProvider);
  final category = ref.watch(pantryCategoryFilterProvider);
  final query = ref.watch(pantrySearchQueryProvider).toLowerCase();

  return pantryAsync.whenData((items) {
    var filtered = items;
    if (category != null) {
      filtered = filtered.where((i) => i.category == category).toList();
    }
    if (query.isNotEmpty) {
      filtered =
          filtered.where((i) => i.name.toLowerCase().contains(query)).toList();
    }
    return filtered;
  });
});

// ── Grouped pantry (by category) ─────────────────────────────────────────────
final groupedPantryProvider =
    Provider<AsyncValue<Map<String, List<Ingredient>>>>((ref) {
  final filtered = ref.watch(filteredPantryProvider);
  return filtered.whenData((items) {
    final Map<String, List<Ingredient>> grouped = {};
    for (final item in items) {
      grouped.putIfAbsent(item.category, () => []).add(item);
    }
    // Sort categories by name
    return Map.fromEntries(
      grouped.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
  });
});

// ── Pantry notifier (actions) ─────────────────────────────────────────────────
final pantryNotifierProvider =
    AsyncNotifierProvider<PantryNotifier, void>(PantryNotifier.new);

class PantryNotifier extends AsyncNotifier<void> {
  static const _uuid = Uuid();

  @override
  Future<void> build() async {}

  Future<void> addIngredient(String name, String category) async {
    final ingredient = Ingredient(
      id: _uuid.v4(),
      name: name,
      category: category,
      addedAt: DateTime.now(),
    );
    await ref.read(pantryRepositoryProvider).addIngredient(ingredient);
  }

  Future<void> addMany(List<Ingredient> ingredients) async {
    await ref.read(pantryRepositoryProvider).addMany(ingredients);
  }

  Future<void> remove(String id) async {
    await ref.read(pantryRepositoryProvider).removeIngredient(id);
  }

  /// Quickly add a common ingredient from the built-in list.
  Future<void> addCommonIngredient(String name) async {
    // Find the category this ingredient belongs to
    String category = 'Other';
    for (final entry in AppConstants.commonIngredients.entries) {
      if (entry.value.contains(name)) {
        category = entry.key;
        break;
      }
    }
    await addIngredient(name, category);
  }
}
