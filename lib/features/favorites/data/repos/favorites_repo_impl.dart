import 'dart:async';
import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tadbirrah/core/database/app_database.dart';
import 'package:tadbirrah/core/errors/errors/error_model.dart';
import 'package:tadbirrah/core/services/connectivity_service.dart';
import 'package:tadbirrah/core/services/sync_service.dart';
import 'package:tadbirrah/features/favorites/data/repos/favorites_repo.dart';
import 'package:tadbirrah/features/home/data/models/recipe_model.dart';

class FavoritesRepoImpl implements FavoritesRepo {
  final SupabaseClient supabaseClient;
  final AppDatabase appDatabase;
  final ConnectivityService connectivityService;
  final SyncService syncService;

  final _changesController = StreamController<FavoriteChangeEvent>.broadcast();

  FavoritesRepoImpl({
    required this.supabaseClient,
    required this.appDatabase,
    required this.connectivityService,
    required this.syncService,
  });

  @override
  Stream<FavoriteChangeEvent> get onFavoritesChanged =>
      _changesController.stream;

  String? get _userId => supabaseClient.auth.currentUser?.id;

  @override
  Future<Either<ErrorModel, Set<String>>> getFavoriteRecipeIds() async {
    // 1) If offline, read immediately from Drift (0ms, no Supabase warnings!)
    if (!await connectivityService.isConnected) {
      final cached = await appDatabase.getAllCachedFavorites();
      return Right(cached.map((e) => e.recipeId).toSet());
    }
    //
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
    final userId = _userId;
    if (userId == null) return const Right([]);
    // 1) If offline, read immediately from Drift (0ms, no Supabase warnings!)
    if (!await connectivityService.isConnected) {
      final cached = await appDatabase.getAllCachedFavorites();
      final recipes = cached
          .map((row) => RecipeModel.fromJson(
                jsonDecode(row.recipeJson) as Map<String, dynamic>,
              ))
          .toList();
      return Right(recipes);
    }

    // 2) Push any pending offline edits to Supabase BEFORE pulling fresh data
    if (await appDatabase.hasPendingSyncForTable('favorites')) {
      await syncService.syncPendingChanges();
    }
    try {
      final response = await supabaseClient
          .from('favorites')
          .select('recipes(*, recipe_ingredients(*, ingredients(*)))')
          .eq('household_id', userId)
          .order('created_at', ascending: false);

      final rawRecipes = (response as List<dynamic>)
          .map((e) => (e as Map<String, dynamic>)['recipes'])
          .whereType<Map<String, dynamic>>()
          .toList();

      // Cache the raw recipe JSON locally so we don't need RecipeModel.toJson()
      final companions = rawRecipes.map((json) {
        return CachedFavoritesCompanion.insert(
          recipeId: json['id'] as String,
          recipeJson: jsonEncode(json),
        );
      }).toList();
      await appDatabase.replaceAllFavorites(companions);

      return Right(rawRecipes.map(RecipeModel.fromJson).toList());
    } on PostgrestException catch (e) {
      return Left(ErrorModel(errorMessage: e.message));
    } catch (_) {
      final cached = await appDatabase.getAllCachedFavorites();
      if (cached.isNotEmpty) {
        return Right(
          cached
              .map(
                (row) => RecipeModel.fromJson(
                  jsonDecode(row.recipeJson) as Map<String, dynamic>,
                ),
              )
              .toList(),
        );
      }
      return const Left(
        ErrorModel(
          errorMessage:
              'تعذر تحميل الوصفات المفضلة، تأكد من الاتصال بالإنترنت.',
        ),
      );
    }
  }

  @override
  Future<Either<ErrorModel, void>> toggleFavorite({
    required String recipeId,
    required bool isCurrentlyFavorite,
    RecipeModel? recipe,
  }) async {
    final userId = _userId;
    if (userId == null) {
      return const Left(ErrorModel(errorMessage: 'يرجى تسجيل الدخول أولاً.'));
    }

    // 1) Local-first update in Drift + notify listeners immediately
    if (isCurrentlyFavorite) {
      await appDatabase.deleteCachedFavorite(recipeId);
    } else if (recipe != null) {
      await appDatabase.upsertCachedFavorite(
        CachedFavoritesCompanion.insert(
          recipeId: recipeId,
          recipeJson: jsonEncode(recipe.toJson()),
        ),
      );
    }
    _changesController.add((
      recipeId: recipeId,
      isFavorite: !isCurrentlyFavorite,
    ));

    final payload = <String, dynamic>{
      'household_id': userId,
      'recipe_id': recipeId,
    };

    // 2) If offline -> enqueue in SyncQueue and return immediately!
    if (!await connectivityService.isConnected) {
      await appDatabase.enqueueSync(
        tableName: 'favorites',
        operation: isCurrentlyFavorite ? 'delete' : 'upsert',
        recordId: recipeId,
        payload: isCurrentlyFavorite ? null : jsonEncode(payload),
      );
      return const Right(null);
    }

    // 3) If online -> sync directly with Supabase (enqueue on network error)
    try {
      if (isCurrentlyFavorite) {
        await supabaseClient
            .from('favorites')
            .delete()
            .eq('household_id', userId)
            .eq('recipe_id', recipeId);
      } else {
        await supabaseClient.from('favorites').upsert(payload);
      }
      return const Right(null);
    } catch (_) {
      await appDatabase.enqueueSync(
        tableName: 'favorites',
        operation: isCurrentlyFavorite ? 'delete' : 'upsert',
        recordId: recipeId,
        payload: isCurrentlyFavorite ? null : jsonEncode(payload),
      );
      return const Right(null);
    }
  }
}
