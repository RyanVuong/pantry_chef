import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_providers.dart';
import '../domain/ingredient.dart';
import '../../../core/constants/app_constants.dart';

final pantryRepositoryProvider = Provider<PantryRepository>((ref) {
  final user = ref.watch(currentUserProvider);
  return PantryRepository(
    firestore: FirebaseFirestore.instance,
    uid: user?.uid ?? '',
  );
});

class PantryRepository {
  final FirebaseFirestore _firestore;
  final String _uid;

  PantryRepository({
    required FirebaseFirestore firestore,
    required String uid,
  })  : _firestore = firestore,
        _uid = uid;

  CollectionReference<Map<String, dynamic>> get _pantryRef => _firestore
      .collection(AppConstants.usersCollection)
      .doc(_uid)
      .collection(AppConstants.pantryCollection);

  /// Real-time stream of the user's pantry.
  Stream<List<Ingredient>> watchPantry() {
    return _pantryRef
        .orderBy('addedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => Ingredient.fromJson({...doc.data(), 'id': doc.id}))
            .toList());
  }

  Future<void> addIngredient(Ingredient ingredient) async {
    await _pantryRef.doc(ingredient.id).set(ingredient.toJson());
  }

  Future<void> removeIngredient(String id) async {
    await _pantryRef.doc(id).delete();
  }

  Future<void> addMany(List<Ingredient> ingredients) async {
    final batch = _firestore.batch();
    for (final ing in ingredients) {
      batch.set(_pantryRef.doc(ing.id), ing.toJson());
    }
    await batch.commit();
  }
}
