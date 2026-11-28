import 'package:dartz/dartz.dart';
import 'package:tadbirrah/core/errors/errors/error_model.dart';
import 'package:tadbirrah/features/household_setup/data/models/household_model.dart';
import 'package:tadbirrah/features/household_setup/data/models/ingredient_model.dart';

abstract class HouseholdRepo {
  // Get random ingredients to preview in the disliked ingredients section
  Future<Either<ErrorModel, List<IngredientModel>>>
      getPreviewDislikedIngredients({int limit = 5});

  // Save household setup data to Supabase
  Future<Either<ErrorModel, HouseholdModel>> saveHouseholdSetup({
    required String name,
    required int familySize,
    required double dailyBudget,
    required List<String> preferredCategories,
    required List<String> dislikedIngredientIds,
  });
}