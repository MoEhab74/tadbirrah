import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tadbirrah/core/cache/cache_helper.dart';
import 'package:tadbirrah/core/functions/pantry_unit_converter.dart';
import 'package:tadbirrah/core/routing/app_router.dart';
import 'package:tadbirrah/core/routing/app_routes.dart';
import 'package:tadbirrah/core/services/get_it_service.dart';
import 'package:tadbirrah/core/shared/household/data/models/household_model.dart';
import 'package:tadbirrah/core/shared/household/data/models/ingredient_model.dart';
import 'package:tadbirrah/features/home/data/models/recipe_ingredient_model.dart';
import 'package:tadbirrah/features/home/data/models/recipe_model.dart';
import 'package:tadbirrah/features/home/data/services/recipe_recommendation_engine.dart';
import 'package:tadbirrah/features/kitchen/data/models/pantry_item_model.dart';
import 'package:tadbirrah/features/recipe_details/presentation/manager/cubit/recipe_details_cubit.dart';
import 'package:tadbirrah/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await CacheHelper.init();
    await getIt.reset();
    await setupGetIt();
    AppRouter.init(AppRoutes.onboarding);
  });

  testWidgets('TadbirrahApp renders onboarding route without errors', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('ar'), Locale('en')],
        startLocale: const Locale('ar'),
        path: 'assets/localization',
        fallbackLocale: const Locale('ar'),
        child: const TadbirrahApp(),
      ),
    );
    await tester.pump(const Duration(seconds: 2));

    expect(find.byType(TadbirrahApp), findsOneWidget);
  });

  group('Pantry unit conversion & cost consistency', () {
    test('converts grams to kilograms and milliliters to liters', () {
      expect(
        convertPantryQuantity(500, fromUnit: 'جم', toUnit: 'كيلو'),
        closeTo(0.5, 0.0001),
      );
      expect(
        convertPantryQuantity(1.5, fromUnit: 'كيلو', toUnit: 'جم'),
        closeTo(1500, 0.0001),
      );
      expect(
        convertPantryQuantity(250, fromUnit: 'مل', toUnit: 'لتر'),
        closeTo(0.25, 0.0001),
      );
    });

    test('Home engine and RecipeDetailsState compute identical missing cost', () {
      const chickenIng = IngredientModel(
        id: 'ing-chicken',
        nameAr: 'فراخ',
        category: 'دواجن',
        defaultUnit: 'كيلو',
        avgPricePerUnit: 100,
      );
      const recipe = RecipeModel(
        id: 'rec-1',
        nameAr: 'فراخ مشوية',
        category: 'فراخ',
        baseServings: 4,
        ingredients: [
          RecipeIngredientModel(
            id: 'ri-1',
            recipeId: 'rec-1',
            ingredientId: 'ing-chicken',
            quantity: 1.0,
            unit: 'كيلو',
            ingredient: chickenIng,
          ),
        ],
      );
      const household = HouseholdModel(
        id: 'hh-1',
        familySize: 4,
        dailyBudget: 200,
      );
      // User has 250g (0.25 kg) in pantry -> missing 0.75 kg -> 75 EGP
      const pantry = [
        PantryItemModel(
          id: 'p-1',
          householdId: 'hh-1',
          ingredientId: 'ing-chicken',
          quantity: 250,
          unit: 'جم',
          storageLocation: 'الفريزر',
          ingredient: chickenIng,
        ),
      ];

      final engineResult = RecipeRecommendationEngine().evaluateRecipes(
        recipes: const [recipe],
        household: household,
        pantryItems: pantry,
      ).first;

      final detailsState = RecipeDetailsState(
        recipe: recipe,
        servings: 4,
        pantryByIngredient: groupPantryByIngredientId(pantry),
      );

      expect(engineResult.missingCostEgp, 75);
      expect(detailsState.missingCostEgp, 75);
      expect(engineResult.availableCount, detailsState.availableRequiredCount);
      expect(engineResult.matchPercent, detailsState.matchPercent);
    });

    test('optional disliked ingredients do not exclude recipes and ties favor cheaper meals', () {
      const rice = IngredientModel(
        id: 'ing-rice',
        nameAr: 'أرز',
        category: 'أساسيات وبقوليات',
        defaultUnit: 'كيلو',
        avgPricePerUnit: 30,
      );
      const chili = IngredientModel(
        id: 'ing-chili',
        nameAr: 'فلفل حامي',
        category: 'خضار',
        defaultUnit: 'كيلو',
        avgPricePerUnit: 25,
      );
      const expensive = RecipeModel(
        id: 'rec-exp',
        nameAr: 'أكلة أغلى',
        category: 'اقتصادي',
        baseServings: 4,
        ingredients: [
          RecipeIngredientModel(
            id: 'ri-e1',
            recipeId: 'rec-exp',
            ingredientId: 'ing-rice',
            quantity: 2.0,
            unit: 'كيلو',
            ingredient: rice,
          ),
        ],
      );
      const cheaperWithOptionalChili = RecipeModel(
        id: 'rec-cheap',
        nameAr: 'أكلة أوفر',
        category: 'اقتصادي',
        baseServings: 4,
        ingredients: [
          RecipeIngredientModel(
            id: 'ri-c1',
            recipeId: 'rec-cheap',
            ingredientId: 'ing-rice',
            quantity: 1.0,
            unit: 'كيلو',
            ingredient: rice,
          ),
          RecipeIngredientModel(
            id: 'ri-c2',
            recipeId: 'rec-cheap',
            ingredientId: 'ing-chili',
            quantity: 0.1,
            unit: 'كيلو',
            isOptional: true,
            ingredient: chili,
          ),
        ],
      );

      const household = HouseholdModel(
        id: 'hh-1',
        familySize: 4,
        dailyBudget: 150,
        preferredCategories: ['اقتصادي'],
        dislikedIngredientIds: ['ing-chili'],
      );

      final ranked = RecipeRecommendationEngine().recommend(
        allRecipes: const [expensive, cheaperWithOptionalChili],
        household: household,
        pantryItems: const [],
        recentMealLogRecipeIds: const {},
      );

      expect(ranked.length, 2);
      expect(ranked.first.recipe.id, 'rec-cheap');
    });

    test('computePantryDeductions scales quantities, converts units, and marks depleted items for deletion', () {
      const pantry = [
        PantryItemModel(
          id: 'p-rice',
          householdId: 'hh-1',
          ingredientId: 'ing-rice',
          quantity: 2.0,
          unit: 'كيلو',
          storageLocation: 'دولاب الخزين',
        ),
        PantryItemModel(
          id: 'p-onion',
          householdId: 'hh-1',
          ingredientId: 'ing-onion',
          quantity: 250,
          unit: 'جم',
          storageLocation: 'درج الثلاجة',
        ),
      ];

      // Base servings = 4, cooked for 8 servings (2x scale):
      // - Rice: 250g * 2 = 500g = 0.5kg -> 2.0 - 0.5 = 1.5kg remaining
      // - Onion: 0.15kg * 2 = 0.30kg = 300g >= 250g -> depleted (shouldDelete)
      // - Garlic: not in pantry -> ignored
      const ingredients = [
        RecipeIngredientModel(
          id: 'ri-1',
          recipeId: 'rec-1',
          ingredientId: 'ing-rice',
          quantity: 250,
          unit: 'جم',
        ),
        RecipeIngredientModel(
          id: 'ri-2',
          recipeId: 'rec-1',
          ingredientId: 'ing-onion',
          quantity: 0.15,
          unit: 'كيلو',
        ),
        RecipeIngredientModel(
          id: 'ri-3',
          recipeId: 'rec-1',
          ingredientId: 'ing-garlic',
          quantity: 50,
          unit: 'جم',
        ),
      ];

      final plan = computePantryDeductions(
        pantryItems: pantry,
        recipeIngredients: ingredients,
        baseServings: 4,
        servings: 8,
      );

      expect(plan.length, 2);
      expect(plan[0].pantryItemId, 'p-rice');
      expect(plan[0].shouldDelete, isFalse);
      expect(plan[0].newQuantity, closeTo(1.5, 0.001));

      expect(plan[1].pantryItemId, 'p-onion');
      expect(plan[1].shouldDelete, isTrue);
      expect(plan[1].newQuantity, isNull);
    });

    test('Rescue Boost prioritizes recipes using expiring pantry items and finds best rescue meal', () {
      const chicken = IngredientModel(
        id: 'ing-chicken',
        nameAr: 'فراخ',
        category: 'دواجن',
        defaultUnit: 'كيلو',
        avgPricePerUnit: 110,
      );
      const pasta = IngredientModel(
        id: 'ing-pasta',
        nameAr: 'مكرونة',
        category: 'أساسيات وبقوليات',
        defaultUnit: 'كيلو',
        avgPricePerUnit: 32,
      );

      const pastaRecipe = RecipeModel(
        id: 'rec-pasta',
        nameAr: 'مكرونة بالصلصة',
        category: 'اقتصادي',
        baseServings: 4,
        ingredients: [
          RecipeIngredientModel(
            id: 'ri-p1',
            recipeId: 'rec-pasta',
            ingredientId: 'ing-pasta',
            quantity: 0.5,
            unit: 'كيلو',
            ingredient: pasta,
          ),
        ],
      );

      const chickenRecipe = RecipeModel(
        id: 'rec-chicken',
        nameAr: 'صينية فراخ',
        category: 'فراخ',
        baseServings: 4,
        ingredients: [
          RecipeIngredientModel(
            id: 'ri-c1',
            recipeId: 'rec-chicken',
            ingredientId: 'ing-chicken',
            quantity: 1.0,
            unit: 'كيلو',
            ingredient: chicken,
          ),
        ],
      );

      final tomorrow = DateTime.now().add(const Duration(days: 1));
      final nextMonth = DateTime.now().add(const Duration(days: 30));

      final pantry = [
        PantryItemModel(
          id: 'p-chicken',
          householdId: 'hh-1',
          ingredientId: 'ing-chicken',
          quantity: 1.0,
          unit: 'كيلو',
          expiryDate: tomorrow,
          ingredient: chicken,
        ),
        PantryItemModel(
          id: 'p-pasta',
          householdId: 'hh-1',
          ingredientId: 'ing-pasta',
          quantity: 1.0,
          unit: 'كيلو',
          expiryDate: nextMonth,
          ingredient: pasta,
        ),
      ];

      expect(pantry[0].isExpiringSoon(), isTrue);
      expect(pantry[1].isExpiringSoon(), isFalse);

      // Even though 'اقتصادي' is preferred, chicken is expiring tomorrow so Rescue Boost (+25) wins!
      const household = HouseholdModel(
        id: 'hh-1',
        familySize: 4,
        dailyBudget: 200,
        preferredCategories: ['اقتصادي'],
      );

      final engine = RecipeRecommendationEngine();
      final ranked = engine.recommend(
        allRecipes: const [pastaRecipe, chickenRecipe],
        household: household,
        pantryItems: pantry,
        recentMealLogRecipeIds: const {},
      );

      expect(ranked.first.recipe.id, 'rec-chicken');
      expect(ranked.first.rescuedIngredientNames, contains('فراخ'));

      final bestRescue = engine.findBestRescueRecipeForIngredient(
        ingredientId: 'ing-chicken',
        allRecipes: const [pastaRecipe, chickenRecipe],
        household: household,
        pantryItems: pantry,
      );
      expect(bestRescue?.recipe.id, 'rec-chicken');
    });
  });
}
