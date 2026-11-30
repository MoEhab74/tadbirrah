import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tadbirrah/core/errors/errors/error_model.dart';
import 'package:tadbirrah/features/home/data/models/recipe_model.dart';
import 'package:tadbirrah/features/home/data/repos/home_repo.dart';

class HomeRepoImpl implements HomeRepo {
  final SupabaseClient supabaseClient;

  HomeRepoImpl({required this.supabaseClient});

  String? get _userId => supabaseClient.auth.currentUser?.id;

  @override
  Future<Either<ErrorModel, List<RecipeModel>>>
      getAllRecipesWithIngredients() async {
    try {
      final response = await supabaseClient
          .from('recipes')
          .select('*, recipe_ingredients(*, ingredients(*))')
          .order('name_ar', ascending: true);

      final recipes = (response as List<dynamic>)
          .map((e) => RecipeModel.fromJson(e as Map<String, dynamic>))
          .toList();

      return Right(recipes);
    } on PostgrestException catch (e) {
      return Left(ErrorModel(errorMessage: e.message));
    } catch (_) {
      return const Left(
        ErrorModel(errorMessage: 'تعذر تحميل الوصفات، تأكد من الاتصال بالإنترنت.'),
      );
    }
  }

  @override
  Future<Either<ErrorModel, Set<String>>> getRecentMealLogIds({
    int days = 7,
  }) async {
    try {
      final userId = _userId;
      if (userId == null) return const Right({});

      final cutoff = DateTime.now()
          .subtract(Duration(days: days))
          .toIso8601String()
          .split('T')
          .first;

      final response = await supabaseClient
          .from('meal_logs')
          .select('recipe_id')
          .eq('household_id', userId)
          .gte('cooked_at', cutoff);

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
