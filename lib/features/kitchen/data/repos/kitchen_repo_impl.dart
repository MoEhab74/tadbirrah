import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:drift/drift.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tadbirrah/core/database/app_database.dart';
import 'package:tadbirrah/core/errors/errors/error_model.dart';
import 'package:tadbirrah/core/shared/household/data/models/ingredient_model.dart';
import 'package:tadbirrah/features/kitchen/data/models/pantry_item_model.dart';
import 'package:tadbirrah/features/kitchen/data/repos/kitchen_repo.dart';

class KitchenRepoImpl implements KitchenRepo {
  final SupabaseClient supabaseClient;
  final _pantryChangesController = StreamController<void>.broadcast();
  final AppDatabase appDatabase;

  KitchenRepoImpl({required this.supabaseClient, required this.appDatabase});

  @override
  Stream<void> get onPantryChanged => _pantryChangesController.stream;

  String? get _userId => supabaseClient.auth.currentUser?.id;

  @override
  Future<Either<ErrorModel, List<PantryItemModel>>> getPantryItems() async {
    try {
      final userId = _userId;
      if (userId == null) {
        return const Left(ErrorModel(errorMessage: 'يرجى تسجيل الدخول أولاً.'));
      }

      final response = await supabaseClient
          .from('pantry_items')
          .select('*, ingredients(*)')
          .eq('household_id', userId)
          .order('storage_location', ascending: true);

      final items = (response as List<dynamic>)
          .map((e) => PantryItemModel.fromJson(e as Map<String, dynamic>))
          .toList();

      // 1) Cache the fetched pantry items locally for future offline use.
      final companions = items.map((item) => _toCompanion(item)).toList();
      await appDatabase.replacePantryItems(companions);
      _pantryChangesController.add(null);

      return Right(items);
    } on PostgrestException catch (e) {
      return Left(ErrorModel(errorMessage: e.message));
    } catch (_) {
      // 2) Offline fallback: read cached pantry items from Drift.
      final cached = await appDatabase.getAllCachedPantryItems();
      if (cached.isNotEmpty) {
        final models = cached.map((row) => _toModel(row)).toList();
        return Right(models);
      }

      return const Left(
        ErrorModel(errorMessage: 'تعذر تحميل مكونات المطبخ، حاول مرة أخرى.'),
      );
    }
  }

  @override
  Future<Either<ErrorModel, PantryItemModel>> addPantryItem({
    required String ingredientId,
    required double quantity,
    required String unit,
    required String storageLocation,
    DateTime? expiryDate,
  }) async {
    try {
      final userId = _userId;
      if (userId == null) {
        return const Left(ErrorModel(errorMessage: 'يرجى تسجيل الدخول أولاً.'));
      }

      final response = await supabaseClient
          .from('pantry_items')
          .insert({
            'household_id': userId,
            'ingredient_id': ingredientId,
            'quantity': quantity,
            'unit': unit,
            'storage_location': storageLocation,
            if (expiryDate != null)
              'expiry_date': expiryDate.toIso8601String().split('T').first,
          })
          .select('*, ingredients(*)')
          .single();

      final item = PantryItemModel.fromJson(response);
      // 3) Cache the new pantry item locally.
      final companion = _toCompanion(item);
      await appDatabase.addOrUpdatePantryItem(companion);
      _pantryChangesController.add(null);
      return Right(item);
    } on PostgrestException catch (e) {
      return Left(ErrorModel(errorMessage: e.message));
    } catch (_) {
      return const Left(
        ErrorModel(errorMessage: 'تعذر إضافة المكون للمطبخ، حاول مرة أخرى.'),
      );
    }
  }

  @override
  Future<Either<ErrorModel, PantryItemModel>> updatePantryItem({
    required String id,
    required double quantity,
    String? unit,
    String? storageLocation,
    DateTime? expiryDate,
  }) async {
    try {
      final data = <String, dynamic>{
        'quantity': quantity,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
        if (unit != null) 'unit': unit,
        if (storageLocation != null) 'storage_location': storageLocation,
        if (expiryDate != null)
          'expiry_date': expiryDate.toIso8601String().split('T').first,
      };

      final response = await supabaseClient
          .from('pantry_items')
          .update(data)
          .eq('id', id)
          .select('*, ingredients(*)')
          .single();

      final item = PantryItemModel.fromJson(response);
      // 4) Update the cached pantry item locally.
      final companion = _toCompanion(item);
      await appDatabase.addOrUpdatePantryItem(companion);
      _pantryChangesController.add(null);
      return Right(item);
    } on PostgrestException catch (e) {
      return Left(ErrorModel(errorMessage: e.message));
    } catch (_) {
      return const Left(
        ErrorModel(errorMessage: 'تعذر تحديث كمية المكون، حاول مرة أخرى.'),
      );
    }
  }

  @override
  Future<Either<ErrorModel, void>> deletePantryItem(String id) async {
    try {
      await supabaseClient.from('pantry_items').delete().eq('id', id);
      // 5) Delete the pantry item from the local cache.
      await appDatabase.deletePantryItem(id);
      _pantryChangesController.add(null);
      return const Right(null);
    } on PostgrestException catch (e) {
      return Left(ErrorModel(errorMessage: e.message));
    } catch (_) {
      return const Left(
        ErrorModel(errorMessage: 'تعذر حذف المكون، حاول مرة أخرى.'),
      );
    }
  }

  CachedPantryItemsCompanion _toCompanion(PantryItemModel item) {
    return CachedPantryItemsCompanion.insert(
      id: item.id,
      householdId: item.householdId,
      ingredientId: item.ingredientId ?? '',
      customName: Value(item.customName),
      quantity: item.quantity,
      unit: item.unit,
      storageLocation: item.storageLocation,
      ingredientNameAr: Value(item.ingredient?.nameAr),
      ingredientCategory: Value(item.ingredient?.category),
      ingredientAvgPricePerUnit: Value(item.ingredient?.avgPricePerUnit ?? 0),
    );
  }

  PantryItemModel _toModel(CachedPantryItem row) {
    return PantryItemModel(
      id: row.id,
      householdId: row.householdId,
      ingredientId: row.ingredientId.isEmpty ? null : row.ingredientId,
      customName: row.customName,
      quantity: row.quantity,
      unit: row.unit,
      storageLocation: row.storageLocation,
      ingredient: row.ingredientId.isNotEmpty
          ? IngredientModel(
              id: row.ingredientId,
              nameAr: row.ingredientNameAr ?? '',
              category: row.ingredientCategory ?? 'أخرى',
              defaultUnit: row.unit,
              avgPricePerUnit: row.ingredientAvgPricePerUnit,
            )
          : null,
    );
  }
}
