import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_constants.dart';
import '../../features/recipes/domain/recipe.dart';

final spoonacularServiceProvider = Provider<SpoonacularService>((ref) {
  return SpoonacularService();
});

class SpoonacularService {
  late final Dio _dio;

  SpoonacularService() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.spoonacularBaseUrl,
      queryParameters: {'apiKey': AppConstants.spoonacularApiKey},
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ));
  }

  /// Returns recipes that use the supplied ingredients.
  /// [ingredients] – comma-joined ingredient names
  /// [number]      – max results (default 20)
  /// [ranking]     – 1 = maximise used ingredients, 2 = minimise missing ones
  Future<List<RecipeSearchResult>> findByIngredients({
    required List<String> ingredients,
    int number = 30,
    int ranking = 1,
    bool ignorePantry = true,
  }) async {
    final response = await _dio.get(
      '/recipes/findByIngredients',
      queryParameters: {
        'ingredients': ingredients.join(','),
        'number': number,
        'ranking': ranking,
        'ignorePantry': ignorePantry,
      },
    );
    final List<dynamic> data = response.data as List<dynamic>;
    return data
        .map((e) => RecipeSearchResult.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Returns full recipe information including nutrition, instructions, etc.
  Future<RecipeDetail> getRecipeDetail(int id) async {
    final response = await _dio.get(
      '/recipes/$id/information',
      queryParameters: {'includeNutrition': false},
    );
    return RecipeDetail.fromJson(response.data as Map<String, dynamic>);
  }

  /// Searches recipes by query string (used for the search bar).
  Future<List<RecipeSearchResult>> searchRecipes({
    required String query,
    int number = 20,
  }) async {
    final response = await _dio.get(
      '/recipes/complexSearch',
      queryParameters: {
        'query': query,
        'number': number,
        'addRecipeInformation': true,
      },
    );
    final results = (response.data['results'] as List<dynamic>);
    return results
        .map((e) => RecipeSearchResult.fromSearchJson(e as Map<String, dynamic>))
        .toList();
  }
}
