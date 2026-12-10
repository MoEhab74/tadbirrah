import 'package:dartz/dartz.dart';
import 'package:tadbirrah/core/errors/errors/error_model.dart';
import 'package:tadbirrah/core/shared/household/data/models/household_model.dart';
import 'package:tadbirrah/core/shared/household/data/models/ingredient_model.dart';

abstract class HouseholdRepo {
  /// Emits the updated [HouseholdModel] whenever household settings change.
  Stream<HouseholdModel> get onHouseholdChanged;

  /// Fetch the current authenticated user's household profile from Supabase.
  Future<Either<ErrorModel, HouseholdModel>> getHousehold();

  /// Get all ingredients from Supabase for preview & searchable bottom sheet.
  Future<Either<ErrorModel, List<IngredientModel>>> getAllIngredients();

  /// Save initial household setup data to Supabase (marks onboarding_completed = true).
  Future<Either<ErrorModel, HouseholdModel>> saveHouseholdSetup({
    required String name,
    required int familySize,
    required double dailyBudget,
    required List<String> preferredCategories,
    required List<String> dislikedIngredientIds,
  });

  /// Update an existing household profile in Supabase.
  Future<Either<ErrorModel, HouseholdModel>> updateHousehold(
    HouseholdModel household,
  );
}
