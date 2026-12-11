import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tadbirrah/core/errors/errors/error_model.dart';
import 'package:tadbirrah/features/recipe_details/data/models/cooking_note_model.dart';
import 'package:tadbirrah/features/recipe_details/data/repos/recipe_details_repo.dart';

class RecipeDetailsRepoImpl implements RecipeDetailsRepo {
  final SupabaseClient supabaseClient;
  final _mealLoggedController = StreamController<String>.broadcast();
  final _notesChangedController = StreamController<void>.broadcast();

  RecipeDetailsRepoImpl({required this.supabaseClient});

  @override
  Stream<String> get onMealLogged => _mealLoggedController.stream;

  @override
  Stream<void> get onNotesChanged => _notesChangedController.stream;

  String? get _userId => supabaseClient.auth.currentUser?.id;

  String get _todayIsoDate => DateTime.now().toIso8601String().split('T').first;

  @override
  Future<Either<ErrorModel, List<CookingNoteModel>>> getCookingNotes(
    String recipeId,
  ) async {
    try {
      final userId = _userId;
      if (userId == null) return const Right([]);

      final response = await supabaseClient
          .from('cooking_notes')
          .select()
          .eq('household_id', userId)
          .eq('recipe_id', recipeId)
          .order('updated_at', ascending: false);

      final notes = (response as List<dynamic>)
          .map((e) => CookingNoteModel.fromJson(e as Map<String, dynamic>))
          .toList();

      return Right(notes);
    } on PostgrestException catch (e) {
      return Left(ErrorModel(errorMessage: e.message));
    } catch (_) {
      return const Left(
        ErrorModel(errorMessage: 'تعذر تحميل الملاحظات، حاول مرة أخرى.'),
      );
    }
  }

  @override
  Future<Either<ErrorModel, Set<String>>> getRecipeIdsWithNotes() async {
    try {
      final userId = _userId;
      if (userId == null) return const Right({});

      final response = await supabaseClient
          .from('cooking_notes')
          .select('recipe_id')
          .eq('household_id', userId);

      final ids = (response as List<dynamic>)
          .map((e) => (e as Map<String, dynamic>)['recipe_id'] as String?)
          .whereType<String>()
          .toSet();

      return Right(ids);
    } catch (_) {
      return const Right({});
    }
  }

  @override
  Future<Either<ErrorModel, CookingNoteModel>> addCookingNote({
    required String recipeId,
    required String content,
  }) async {
    try {
      final userId = _userId;
      if (userId == null) {
        return const Left(ErrorModel(errorMessage: 'برجاء تسجيل الدخول أولاً.'));
      }

      final response = await supabaseClient
          .from('cooking_notes')
          .insert({
            'household_id': userId,
            'recipe_id': recipeId,
            'content': content.trim(),
          })
          .select()
          .single();

      final saved = CookingNoteModel.fromJson(response);
      _notesChangedController.add(null);
      return Right(saved);
    } on PostgrestException catch (e) {
      return Left(ErrorModel(errorMessage: e.message));
    } catch (_) {
      return const Left(
        ErrorModel(errorMessage: 'تعذر حفظ الملاحظة، تأكد من الاتصال بالإنترنت.'),
      );
    }
  }

  @override
  Future<Either<ErrorModel, void>> deleteCookingNote(String noteId) async {
    try {
      final userId = _userId;
      if (userId == null) return const Right(null);

      await supabaseClient
          .from('cooking_notes')
          .delete()
          .eq('id', noteId)
          .eq('household_id', userId);

      _notesChangedController.add(null);
      return const Right(null);
    } on PostgrestException catch (e) {
      return Left(ErrorModel(errorMessage: e.message));
    } catch (_) {
      return const Left(
        ErrorModel(errorMessage: 'تعذر حذف الملاحظة، حاول مرة أخرى.'),
      );
    }
  }

  @override
  Future<Either<ErrorModel, bool>> isCookedToday(String recipeId) async {
    try {
      final userId = _userId;
      if (userId == null) return const Right(false);

      final response = await supabaseClient
          .from('meal_logs')
          .select('id')
          .eq('household_id', userId)
          .eq('recipe_id', recipeId)
          .eq('cooked_at', _todayIsoDate)
          .limit(1);

      return Right((response as List<dynamic>).isNotEmpty);
    } catch (_) {
      return const Right(false);
    }
  }

  @override
  Future<Either<ErrorModel, void>> logMealCookedToday(String recipeId) async {
    try {
      final userId = _userId;
      if (userId == null) {
        return const Left(ErrorModel(errorMessage: 'برجاء تسجيل الدخول أولاً.'));
      }

      await supabaseClient.from('meal_logs').insert({
        'household_id': userId,
        'recipe_id': recipeId,
        'cooked_at': _todayIsoDate,
      });

      _mealLoggedController.add(recipeId);
      return const Right(null);
    } on PostgrestException catch (e) {
      return Left(ErrorModel(errorMessage: e.message));
    } catch (_) {
      return const Left(
        ErrorModel(errorMessage: 'تعذر تسجيل الوجبة، تأكد من الاتصال بالإنترنت.'),
      );
    }
  }
}
