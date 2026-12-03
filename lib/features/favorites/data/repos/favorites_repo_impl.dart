import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tadbirrah/core/errors/errors/error_model.dart';
import 'package:tadbirrah/features/favorites/data/repos/favorites_repo.dart';
import 'package:tadbirrah/features/home/data/models/recipe_model.dart';

class FavoritesRepoImpl implements FavoritesRepo {
  final SupabaseClient supabaseClient;
  final _changesController = StreamController<FavoriteChangeEvent>.broadcast();

  FavoritesRepoImpl({required this.supabaseClient});

  @override
  Stream<FavoriteChangeEvent> get onFavoritesChanged =>
      _changesController.stream;

  String? get _userId => supabaseClient.auth.currentUser?.id;

  @override
  Future<Either<ErrorModel, Set<String>>> getFavoriteRecipeIds() async {
    try {
      final userId = _userId;
      if (userId == null) return const Right({});

      final response = await supabaseClient
          .from('favorites')
          .select('recipe_id')
          .eq('household_id', userId);

      final ids = (response as List<dynamic>)
          .map((e) => e['recipe_id'] as String)
          .toSet();

      return Right(ids);
    } on PostgrestException catch (e) {
      return Left(ErrorModel(errorMessage: e.message));
    } catch (_) {
      return const Right({});
    }
  }

  @override
  Future<Either<ErrorModel, List<RecipeModel>>> getFavoriteRecipes() async {
    try {
      final userId = _userId;
      if (userId == null) return const Right([]);

      final response = await supabaseClient
          .from('favorites')
          .select('recipes(*, recipe_ingredients(*, ingredients(*)))')
          .eq('household_id', userId)
          .order('created_at', ascending: false);

      final recipes = (response as List<dynamic>)
          .map((e) => (e as Map<String, dynamic>)['recipes'])
          .whereType<Map<String, dynamic>>()
          .map(RecipeModel.fromJson)
          .toList();

      return Right(recipes);
    } on PostgrestException catch (e) {
      return Left(ErrorModel(errorMessage: e.message));
    } catch (_) {
      return const Left(
        ErrorModel(
          errorMessage: 'تعذر تحميل الوصفات المفضلة، تأكد من الاتصال بالإنترنت.',
        ),
      );
    }
  }

  @override
  Future<Either<ErrorModel, void>> toggleFavorite({
    required String recipeId,
    required bool isCurrentlyFavorite,
  }) async {
    try {
      final userId = _userId;
      if (userId == null) {
        return const Left(ErrorModel(errorMessage: 'يرجى تسجيل الدخول أولاً.'));
      }

      if (isCurrentlyFavorite) {
        await supabaseClient
            .from('favorites')
            .delete()
            .eq('household_id', userId)
            .eq('recipe_id', recipeId);
      } else {
        await supabaseClient.from('favorites').insert({
          'household_id': userId,
          'recipe_id': recipeId,
        });
      }

      _changesController.add((
        recipeId: recipeId,
        isFavorite: !isCurrentlyFavorite,
      ));

      return const Right(null);
    } on PostgrestException catch (e) {
      return Left(ErrorModel(errorMessage: e.message));
    } catch (_) {
      return const Left(
        ErrorModel(errorMessage: 'تعذر تحديث المفضلة، حاول مرة أخرى.'),
      );
    }
  }
}
