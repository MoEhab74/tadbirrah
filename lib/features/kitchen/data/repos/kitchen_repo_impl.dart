import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tadbirrah/core/errors/errors/error_model.dart';
import 'package:tadbirrah/features/kitchen/data/models/pantry_item_model.dart';
import 'package:tadbirrah/features/kitchen/data/repos/kitchen_repo.dart';

class KitchenRepoImpl implements KitchenRepo {
  final SupabaseClient supabaseClient;
  final _pantryChangesController = StreamController<void>.broadcast();

  KitchenRepoImpl({required this.supabaseClient});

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

      return Right(items);
    } on PostgrestException catch (e) {
      return Left(ErrorModel(errorMessage: e.message));
    } catch (_) {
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

  @override
  Future<Either<ErrorModel, Map<String, Set<String>>>>
      getRecipeRequiredIngredients() async {
    try {
      final response = await supabaseClient
          .from('recipe_ingredients')
          .select('recipe_id, ingredient_id')
          .eq('is_optional', false);

      final Map<String, Set<String>> recipeMap = {};
      for (final row in response as List<dynamic>) {
        final recipeId = row['recipe_id'] as String;
        final ingredientId = row['ingredient_id'] as String;
        recipeMap.putIfAbsent(recipeId, () => <String>{}).add(ingredientId);
      }

      return Right(recipeMap);
    } on PostgrestException catch (e) {
      return Left(ErrorModel(errorMessage: e.message));
    } catch (_) {
      return const Left(
        ErrorModel(errorMessage: 'تعذر حساب عدد الوصفات المتاحة.'),
      );
    }
  }
}
