import 'package:dartz/dartz.dart';
import 'package:tadbirrah/core/errors/errors/error_model.dart';
import 'package:tadbirrah/features/recipe_details/data/models/cooking_note_model.dart';

abstract class RecipeDetailsRepo {
  /// Emits the `recipeId` whenever a meal is logged as cooked today.
  Stream<String> get onMealLogged;

  Future<Either<ErrorModel, List<CookingNoteModel>>> getCookingNotes(
    String recipeId,
  );

  Future<Either<ErrorModel, CookingNoteModel>> addCookingNote({
    required String recipeId,
    required String content,
  });

  Future<Either<ErrorModel, void>> deleteCookingNote(String noteId);

  Future<Either<ErrorModel, bool>> isCookedToday(String recipeId);

  Future<Either<ErrorModel, void>> logMealCookedToday(String recipeId);
}
