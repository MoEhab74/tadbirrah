import 'dart:async';
import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:drift/drift.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tadbirrah/core/cache/cache_helper.dart';
import 'package:tadbirrah/core/database/app_database.dart';
import 'package:tadbirrah/core/errors/errors/error_model.dart';
import 'package:tadbirrah/core/services/connectivity_service.dart';
import 'package:tadbirrah/core/services/sync_service.dart';
import 'package:tadbirrah/core/shared/household/data/models/household_model.dart';
import 'package:tadbirrah/core/shared/household/data/models/ingredient_model.dart';
import 'package:tadbirrah/core/shared/household/data/repos/household_repo.dart';

class HouseholdRepoImpl implements HouseholdRepo {
  final SupabaseClient supabaseClient;
  final AppDatabase appDatabase;
  final ConnectivityService connectivityService;
  final SyncService syncService;
  final _householdChangesController =
      StreamController<HouseholdModel>.broadcast();

  HouseholdRepoImpl({
    required this.supabaseClient,
    required this.appDatabase,
    required this.connectivityService,
    required this.syncService,
  });

  @override
  Stream<HouseholdModel> get onHouseholdChanged =>
      _householdChangesController.stream;

  Future<HouseholdModel?> _readCachedHousehold(String userId) async {
    final row = await appDatabase.getCachedHousehold(userId);
    if (row == null) return null;
    try {
      final map = jsonDecode(row.householdJson) as Map<String, dynamic>;
      return HouseholdModel.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  Future<void> _cacheHousehold(HouseholdModel household) async {
    await appDatabase.upsertCachedHousehold(
      CachedHouseholdsCompanion.insert(
        id: household.id,
        householdJson: jsonEncode(household.toJson()),
        updatedAt: Value(household.updatedAt ?? DateTime.now().toUtc()),
      ),
    );
  }

  Future<void> _enqueueHouseholdSync(
    String userId,
    HouseholdModel household,
  ) async {
    await appDatabase.deletePendingSyncForRecord(
      tableName: 'households',
      recordId: userId,
    );
    final payload = {
      ...household.toUpdateJson(),
      'id': userId,
    };
    await appDatabase.enqueueSync(
      tableName: 'households',
      operation: 'upsert',
      recordId: userId,
      payload: jsonEncode(payload),
    );
  }

  @override
  Future<Either<ErrorModel, HouseholdModel>> getHousehold() async {
    final userId = supabaseClient.auth.currentUser?.id;
    if (userId == null) {
      return const Left(
        ErrorModel(errorMessage: 'يرجى تسجيل الدخول أولاً.'),
      );
    }

    // 1) If offline, return cached household immediately (0ms).
    if (!await connectivityService.isConnected) {
      final cached = await _readCachedHousehold(userId);
      if (cached != null) {
        return Right(cached);
      }
      return const Left(
        ErrorModel(
          errorMessage: 'تعذر تحميل بيانات البيت، تأكد من الاتصال بالإنترنت.',
        ),
      );
    }

    // 2) Push any pending offline household edits before pulling fresh data.
    if (await appDatabase.hasPendingSyncForTable('households')) {
      await syncService.syncPendingChanges();
    }

    try {
      final response = await supabaseClient
          .from('households')
          .select()
          .eq('id', userId)
          .single();

      final household = HouseholdModel.fromJson(response);
      await _cacheHousehold(household);
      return Right(household);
    } on PostgrestException catch (e) {
      return Left(
        ErrorModel(
          statusCode: int.tryParse(e.code ?? ''),
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      final cached = await _readCachedHousehold(userId);
      if (cached != null) {
        return Right(cached);
      }
      return const Left(
        ErrorModel(
          errorMessage: 'تعذر تحميل بيانات البيت، تأكد من الاتصال بالإنترنت.',
        ),
      );
    }
  }

  static const _ingredientsLastSyncKey = 'ingredients_catalog_last_sync_ms';
  static const _catalogRefreshInterval = Duration(hours: 24);

  @override
  Future<Either<ErrorModel, List<IngredientModel>>> getAllIngredients() async {
    // 1) Return cached ingredients immediately (0ms, works offline).
    final cached = await appDatabase.getAllCachedIngredients();
    if (cached.isNotEmpty) {
      final models = cached
          .map(
            (row) => IngredientModel(
              id: row.id,
              nameAr: row.nameAr,
              category: row.category,
              defaultUnit: row.defaultUnit,
              avgPricePerUnit: row.avgPricePerUnit,
            ),
          )
          .toList();

      // Refresh catalog silently in the background if older than 24h so price
      // updates or newly added catalog items eventually reach the device.
      if (_isCatalogStale()) {
        unawaited(_refreshIngredientsFromSupabase());
      }
      return Right(models);
    }

    // 2) First run (empty cache): fetch from Supabase and cache locally.
    try {
      final ingredients = await _refreshIngredientsFromSupabase();
      return Right(ingredients);
    } on PostgrestException catch (e) {
      return Left(
        ErrorModel(
          statusCode: int.tryParse(e.code ?? ''),
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      return const Left(
        ErrorModel(
          errorMessage: 'تعذر تحميل المكونات، تأكد من الاتصال بالإنترنت.',
        ),
      );
    }
  }

  bool _isCatalogStale() {
    final lastMs = CacheHelper.getInt(key: _ingredientsLastSyncKey);
    if (lastMs == null) return true;
    final age = DateTime.now().millisecondsSinceEpoch - lastMs;
    return age >= _catalogRefreshInterval.inMilliseconds;
  }

  Future<List<IngredientModel>> _refreshIngredientsFromSupabase() async {
    final response = await supabaseClient
        .from('ingredients')
        .select()
        .order('name_ar', ascending: true);

    final ingredients = (response as List<dynamic>)
        .map((json) => IngredientModel.fromJson(json as Map<String, dynamic>))
        .toList();

    final companions = ingredients
        .map(
          (item) => CachedIngredientsCompanion.insert(
            id: item.id,
            nameAr: item.nameAr,
            category: item.category,
            defaultUnit: item.defaultUnit,
            avgPricePerUnit: Value(item.avgPricePerUnit),
          ),
        )
        .toList();

    await appDatabase.saveIngredients(companions);
    await CacheHelper.saveData(
      key: _ingredientsLastSyncKey,
      value: DateTime.now().millisecondsSinceEpoch,
    );
    return ingredients;
  }

  @override
  Future<Either<ErrorModel, HouseholdModel>> saveHouseholdSetup({
    required String name,
    required int familySize,
    required double dailyBudget,
    required List<String> preferredCategories,
    required List<String> dislikedIngredientIds,
  }) async {
    final userId = supabaseClient.auth.currentUser?.id;
    if (userId == null) {
      return const Left(
        ErrorModel(errorMessage: 'يرجى تسجيل الدخول أولاً.'),
      );
    }

    final household = HouseholdModel(
      id: userId,
      name: name.trim(),
      familySize: familySize,
      dailyBudget: dailyBudget,
      preferredCategories: preferredCategories,
      dislikedIngredientIds: dislikedIngredientIds,
      onboardingCompleted: true,
    );

    return updateHousehold(household);
  }

  @override
  Future<Either<ErrorModel, HouseholdModel>> updateHousehold(
    HouseholdModel household,
  ) async {
    final userId = supabaseClient.auth.currentUser?.id;
    if (userId == null) {
      return const Left(
        ErrorModel(errorMessage: 'يرجى تسجيل الدخول أولاً.'),
      );
    }

    final localUpdated = household.copyWith(
      id: userId,
      name: household.name.trim(),
      updatedAt: DateTime.now().toUtc(),
    );

    // 1) Update local Drift cache and notify listeners immediately (offline-first).
    await _cacheHousehold(localUpdated);
    _householdChangesController.add(localUpdated);

    // 2) If offline, enqueue for background sync and succeed locally.
    if (!await connectivityService.isConnected) {
      await _enqueueHouseholdSync(userId, localUpdated);
      return Right(localUpdated);
    }

    try {
      final response = await supabaseClient
          .from('households')
          .update(localUpdated.toUpdateJson())
          .eq('id', userId)
          .select()
          .single();

      final updated = HouseholdModel.fromJson(response);
      await _cacheHousehold(updated);
      await appDatabase.deletePendingSyncForRecord(
        tableName: 'households',
        recordId: userId,
      );
      _householdChangesController.add(updated);
      return Right(updated);
    } on PostgrestException catch (e) {
      return Left(
        ErrorModel(
          statusCode: int.tryParse(e.code ?? ''),
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      // Network dropped mid-request: queue the update to sync once online.
      await _enqueueHouseholdSync(userId, localUpdated);
      return Right(localUpdated);
    }
  }
}
