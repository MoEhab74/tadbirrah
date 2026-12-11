import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/functions/animated_snack_bar.dart';
import 'package:tadbirrah/core/functions/app_warning_dialog.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/services/get_it_service.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/features/cooking_mode/presentation/manager/cubit/cooking_mode_cubit.dart';
import 'package:tadbirrah/features/cooking_mode/presentation/views/cooking_mode_view.dart';
import 'package:tadbirrah/features/recipe_details/presentation/manager/cubit/recipe_details_cubit.dart';
import 'package:tadbirrah/features/recipe_details/presentation/widgets/post_cooking_quick_note_sheet.dart';
import 'package:tadbirrah/features/recipe_details/presentation/widgets/recipe_bottom_action_bar.dart';
import 'package:tadbirrah/features/recipe_details/presentation/widgets/recipe_cost_servings_card.dart';
import 'package:tadbirrah/features/recipe_details/presentation/widgets/recipe_details_hero.dart';
import 'package:tadbirrah/features/recipe_details/presentation/widgets/recipe_ingredients_card.dart';
import 'package:tadbirrah/features/recipe_details/presentation/widgets/recipe_notes_card.dart';
import 'package:tadbirrah/features/shopping_list/data/models/shopping_item_model.dart';
import 'package:tadbirrah/features/shopping_list/data/repos/shopping_repo.dart';
import 'package:tadbirrah/features/shopping_list/presentation/manager/cubit/shopping_cubit.dart';
import 'package:tadbirrah/features/shopping_list/presentation/views/shopping_list_view.dart';

class RecipeDetailsView extends StatelessWidget {
  const RecipeDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    final cubit = context.read<RecipeDetailsCubit>();

    return BlocConsumer<RecipeDetailsCubit, RecipeDetailsState>(
      listenWhen: (prev, curr) =>
          (curr.errorMessage != null &&
              prev.errorMessage != curr.errorMessage) ||
          (curr.feedbackMessage != null &&
              prev.feedbackMessage != curr.feedbackMessage),
      listener: (context, state) {
        if (state.errorMessage != null) {
          AppSnackBar.showError(context, message: state.errorMessage!);
        } else if (state.feedbackMessage != null) {
          AppSnackBar.showSuccess(context, message: state.feedbackMessage!);
        }
      },
      builder: (context, state) {
        final recipe = state.recipe;
        if (recipe == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final hasDescription = recipe.descriptionAr != null &&
            recipe.descriptionAr!.trim().isNotEmpty;

        return Scaffold(
          backgroundColor: context.scaffoldBg,
          body: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: EdgeInsetsDirectional.fromSTEB(16.w, 12.h, 16.w, 28.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Hero Image + Floating Back/Favorite + Match & Time Badges
                  RecipeDetailsHero(
                    imageUrl: recipe.imageUrl,
                    matchPercent: state.matchPercent,
                    totalMinutes: recipe.totalTimeMin,
                    category: recipe.category,
                    isFavorite: state.isFavorite,
                    onBackTap: () => Navigator.of(context).maybePop(),
                    onFavoriteTap: cubit.toggleFavorite,
                  ),
                  const AppSizedBox(height: 16),

                  // 2. Title & Description
                  Text(
                    recipe.nameAr,
                    style: AppTextStyles.semiBold20.copyWith(
                      color: context.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (hasDescription) ...[
                    const AppSizedBox(height: 6),
                    Text(
                      recipe.descriptionAr!.trim(),
                      style: AppTextStyles.regular14.copyWith(
                        fontSize: 13.sp,
                        color: context.textSecondary,
                        height: 1.55,
                      ),
                    ),
                  ],
                  const AppSizedBox(height: 16),

                  // 3. Cost & Dynamic Serving Scaling Card
                  RecipeCostServingsCard(
                    missingCostEgp: state.missingCostEgp,
                    savedCostEgp: state.savedCostEgp,
                    availableCount: state.availableRequiredCount,
                    totalCount: state.totalRequiredCount,
                    servings: state.servings,
                    onIncrement: () => cubit.changeServings(1),
                    onDecrement: () => cubit.changeServings(-1),
                  ),
                  const AppSizedBox(height: 16),

                  // 4. Ingredients List (Available vs Missing + Substitutes)
                  RecipeIngredientsCard(
                    state: state,
                    onAddMissingToShoppingTap: () async {
                      if (state.missingCount == 0) {
                        AppSnackBar.showSuccess(
                          context,
                          message: LocaleKeys.recipeNoMissingItems.tr(),
                        );
                        return;
                      }

                      // Only add missing ingredients that aren't already in the shopping list.
                      final newMissingItems = state.requiredIngredients
                          .where(
                            (ing) =>
                                !state.isIngredientAvailable(ing) &&
                                !state.shoppingItemIds
                                    .contains(ing.ingredientId),
                          )
                          .map(
                            (ing) => ShoppingItemModel(
                              ingredientId: ing.ingredientId,
                              nameAr: ing.ingredient?.nameAr ?? '',
                              category: ing.ingredient?.category ?? '',
                              quantity: state.missingQuantity(ing),
                              unit: ing.unit,
                              estimatedCostEgp:
                                  state.missingIngredientCostEgp(ing),
                            ),
                          )
                          .toList();

                      if (newMissingItems.isNotEmpty) {
                        await getIt<ShoppingRepo>()
                            .addOrMergeItems(newMissingItems);
                        if (!context.mounted) return;
                        AppSnackBar.showSuccess(
                          context,
                          message: LocaleKeys.shoppingAddedFromRecipe.tr(
                            namedArgs: {'count': '${newMissingItems.length}'},
                          ),
                        );
                      }

                      if (!context.mounted) return;
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => BlocProvider(
                            create: (_) =>
                                getIt<ShoppingCubit>()..loadItems(),
                            child: const ShoppingListView(),
                          ),
                        ),
                      );

                      // Refresh recipe details (updates pantry & shopping list status)
                      if (context.mounted) {
                        cubit.loadRecipe(recipe, preserveServings: true);
                      }
                    },
                  ),
                  const AppSizedBox(height: 16),

                  // 5. Personal Cooking Notes
                  RecipeNotesCard(
                    notes: state.notes,
                    isSaving: state.isSavingNote,
                    onAddNote: cubit.addNote,
                    onDeleteNote: cubit.deleteNote,
                  ),
                ],
              ),
            ),
          ),

          // 6. Sticky Bottom Action Bar
          bottomNavigationBar: RecipeBottomActionBar(
            isCookedToday: state.isCookedToday,
            isLoggingMeal: state.isLoggingMeal,
            onCookedTodayTap: () async {
              final logged = await cubit.markCookedToday(
                successMessage: LocaleKeys.recipeCookedTodaySuccess.tr(),
              );
              if (!logged || !context.mounted) return;

              if (cubit.hasPantryIngredientsForRecipe) {
                final shouldDeduct = await showAppWarningDialog(
                  context,
                  title: LocaleKeys.recipeDeductPantryTitle.tr(),
                  message: LocaleKeys.recipeDeductPantryMessage.tr(
                    namedArgs: {'name': recipe.nameAr},
                  ),
                  confirmText: LocaleKeys.recipeDeductPantryConfirm.tr(),
                  cancelText: LocaleKeys.recipeDeductPantrySkip.tr(),
                );

                if (shouldDeduct == true && context.mounted) {
                  final count = await cubit.deductUsedIngredientsFromPantry();
                  if (count > 0 && context.mounted) {
                    AppSnackBar.showSuccess(
                      context,
                      message: LocaleKeys.recipeDeductPantrySuccess.tr(
                        namedArgs: {'count': '$count'},
                      ),
                    );
                  }
                }
              }

              if (!context.mounted) return;
              final quickNote = await PostCookingQuickNoteSheet.show(context);
              if (quickNote != null &&
                  quickNote.isNotEmpty &&
                  context.mounted) {
                await cubit.addNote(quickNote);
                if (context.mounted) {
                  AppSnackBar.showSuccess(
                    context,
                    message: LocaleKeys.recipeQuickNoteSavedSuccess.tr(),
                  );
                }
              }
            },
            onStartCookingTap: () async {
              if (state.missingCount > 0) {
                final missingNames = state.requiredIngredients
                    .where((ing) => !state.isIngredientAvailable(ing))
                    .map((ing) => ing.ingredient?.nameAr ?? '')
                    .where((name) => name.isNotEmpty)
                    .take(3)
                    .join('، ');

                final proceed = await showAppWarningDialog(
                  context,
                  title: LocaleKeys.recipeMissingCookTitle.tr(),
                  message: LocaleKeys.recipeMissingCookMessage.tr(
                    namedArgs: {
                      'count': '${state.missingCount}',
                      'items': missingNames,
                    },
                  ),
                  confirmText: LocaleKeys.recipeMissingCookConfirm.tr(),
                  cancelText: LocaleKeys.recipeMissingCookCancel.tr(),
                );

                if (proceed != true || !context.mounted) return;
              }

              final finished = await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => BlocProvider(
                    create: (_) => getIt<CookingModeCubit>()
                      ..startCooking(
                        recipe: recipe,
                        servings: state.servings,
                      ),
                    child: const CookingModeView(),
                  ),
                ),
              );

              if (finished == true && context.mounted) {
                cubit.loadRecipe(recipe, preserveServings: true);
              }
            },
          ),
        );
      },
    );
  }
}
