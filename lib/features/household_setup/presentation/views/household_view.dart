import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:tadbirrah/core/functions/animated_snack_bar.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/routing/app_routes.dart';
import 'package:tadbirrah/core/widgets/app_buttom.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/features/household_setup/presentation/manager/cubit/household_setup_cubit.dart';
import 'package:tadbirrah/features/household_setup/presentation/widgets/daily_budget_card.dart';
import 'package:tadbirrah/features/household_setup/presentation/widgets/disliked_ingredients_section.dart';
import 'package:tadbirrah/features/household_setup/presentation/widgets/family_info_card.dart';
import 'package:tadbirrah/features/household_setup/presentation/widgets/ingredients_search_bottom_sheet.dart';
import 'package:tadbirrah/features/household_setup/presentation/widgets/preferred_categories_section.dart';
import 'package:tadbirrah/features/household_setup/presentation/widgets/setup_progress_header.dart';

class HouseholdView extends StatefulWidget {
  const HouseholdView({super.key});

  @override
  State<HouseholdView> createState() => _HouseholdViewState();
}

class _HouseholdViewState extends State<HouseholdView> {
  final _nameController = TextEditingController();

  Map<String, String> get _previewCategories => {
        'طواجن': LocaleKeys.setupCatCasseroles.tr(),
        'فراخ': LocaleKeys.setupCatChicken.tr(),
        'اقتصادي': LocaleKeys.setupCatBudget.tr(),
        'شعبي': LocaleKeys.setupCatTraditional.tr(),
        'سريع': LocaleKeys.setupCatQuick.tr(),
        'لحوم': LocaleKeys.setupCatMeat.tr(),
      };

  @override
  void initState() {
    super.initState();
    context.read<HouseholdSetupCubit>().loadIngredients();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    final cubit = context.read<HouseholdSetupCubit>();

    return BlocListener<HouseholdSetupCubit, HouseholdSetupState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == HouseholdSetupStatus.success) {
          AppSnackBar.showSuccess(
            context,
            message: LocaleKeys.setupSaveSuccess.tr(),
          );
          debugPrint('Household setup completed. Navigating to Home screen.');
          context.go(AppRoutes.home);
        } else if (state.status == HouseholdSetupStatus.failure &&
            state.errorMessage != null) {
          AppSnackBar.showError(
            context,
            message: state.errorMessage!,
          );
        }
      },
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BlocSelector<HouseholdSetupCubit, HouseholdSetupState, int>(
                  selector: (state) => state.completedSteps,
                  builder: (context, completedSteps) {
                    return SetupProgressHeader(completedSteps: completedSteps);
                  },
                ),
                const AppSizedBox(height: 20),
                BlocSelector<HouseholdSetupCubit, HouseholdSetupState, int>(
                  selector: (state) => state.familySize,
                  builder: (context, familySize) {
                    return FamilyInfoCard(
                      nameController: _nameController,
                      familySize: familySize,
                      onNameChanged: cubit.updateFamilyName,
                      onIncrement: cubit.incrementFamilySize,
                      onDecrement: cubit.decrementFamilySize,
                    );
                  },
                ),
                const AppSizedBox(height: 16),
                BlocSelector<HouseholdSetupCubit, HouseholdSetupState, int?>(
                  selector: (state) => state.selectedBudget,
                  builder: (context, selectedBudget) {
                    return DailyBudgetCard(
                      selectedBudget: selectedBudget,
                      onBudgetSelected: cubit.selectBudget,
                    );
                  },
                ),
                const AppSizedBox(height: 20),
                BlocSelector<HouseholdSetupCubit, HouseholdSetupState,
                    Set<String>>(
                  selector: (state) => state.selectedCategories,
                  builder: (context, selectedCategories) {
                    return PreferredCategoriesSection(
                      categories: _previewCategories,
                      selectedCategories: selectedCategories,
                      onCategoryToggled: cubit.toggleCategory,
                    );
                  },
                ),
                const AppSizedBox(height: 20),
                BlocBuilder<HouseholdSetupCubit, HouseholdSetupState>(
                  buildWhen: (previous, current) =>
                      previous.dislikedIngredientIds !=
                          current.dislikedIngredientIds ||
                      previous.previewDislikedIngredients !=
                          current.previewDislikedIngredients ||
                      previous.isLoadingIngredients !=
                          current.isLoadingIngredients,
                  builder: (context, state) {
                    if (state.isLoadingIngredients &&
                        state.previewDislikedIngredients.isEmpty) {
                      debugPrint('Loading disliked ingredients...');
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      );
                    }
                    final ingredientsMap = {
                      for (final ingredient
                          in state.displayedDislikedIngredients)
                        ingredient.id: ingredient.nameAr,
                    };
                    return DislikedIngredientsSection(
                      ingredients: ingredientsMap,
                      selectedIds: state.dislikedIngredientIds,
                      onIngredientToggled: cubit.toggleDislikedIngredient,
                      onAddMoreTap: () =>
                          IngredientsSearchBottomSheet.show(context),
                    );
                  },
                ),
                const AppSizedBox(height: 28),
                BlocSelector<HouseholdSetupCubit, HouseholdSetupState, bool>(
                  selector: (state) =>
                      state.status == HouseholdSetupStatus.loading,
                  builder: (context, isLoading) {
                    return AppButton(
                      text: LocaleKeys.setupSaveAndStart.tr(),
                      isLoading: isLoading,
                      onPressed: cubit.completeHouseholdSetup,
                    );
                  },
                ),
                const AppSizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}
