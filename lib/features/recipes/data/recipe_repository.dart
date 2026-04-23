import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_providers.dart';
import '../domain/recipe.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/spoonacular_service.dart';

final recipeRepositoryProvider = Provider<RecipeRepository>((ref) {
  final user = ref.watch(currentUserProvider);
  return RecipeRepository(
    spoonacular: ref.watch(spoonacularServiceProvider),
    firestore: FirebaseFirestore.instance,
    uid: user?.uid ?? '',
  );
});

class RecipeRepository {
  final SpoonacularService _spoonacular;
  final FirebaseFirestore _firestore;
  final String _uid;

  RecipeRepository({
    required SpoonacularService spoonacular,
    required FirebaseFirestore firestore,
    required String uid,
  })  : _spoonacular = spoonacular,
        _firestore = firestore,
        _uid = uid;

  CollectionReference<Map<String, dynamic>> get _favoritesRef => _firestore
      .collection(AppConstants.usersCollection)
      .doc(_uid)
      .collection(AppConstants.favoritesCollection);

  // ── Spoonacular ────────────────────────────────────────────────────────────
  Future<List<RecipeSearchResult>> findByIngredients(
      List<String> ingredients) async {
    return _spoonacular.findByIngredients(
      ingredients: ingredients,
      number: 30,
    );
  }

  Future<RecipeDetail> getDetail(int id) => _spoonacular.getRecipeDetail(id);

  // ── Favourites ─────────────────────────────────────────────────────────────
  Stream<List<SavedRecipe>> watchFavorites() {
    return _favoritesRef
        .orderBy('savedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => SavedRecipe.fromJson({...doc.data(), 'id': doc.id}))
            .toList());
  }

  Future<bool> isFavorite(int recipeId) async {
    final doc = await _favoritesRef.doc(recipeId.toString()).get();
    return doc.exists;
  }

  Future<void> saveFavorite(SavedRecipe recipe) async {
    await _favoritesRef.doc(recipe.id.toString()).set(recipe.toJson());
  }

  Future<void> removeFavorite(int recipeId) async {
    await _favoritesRef.doc(recipeId.toString()).delete();
  }
}
