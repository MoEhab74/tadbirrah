import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/functions/animated_snack_bar.dart';
import 'package:tadbirrah/core/functions/app_warning_dialog.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_buttom.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/features/cooking_mode/presentation/manager/cubit/cooking_mode_cubit.dart';
import 'package:tadbirrah/features/cooking_mode/presentation/widgets/cooking_ingredients_strip.dart';
import 'package:tadbirrah/features/cooking_mode/presentation/widgets/cooking_step_card.dart';
import 'package:tadbirrah/features/cooking_mode/presentation/widgets/cooking_timer_card.dart';
import 'package:tadbirrah/features/recipe_details/presentation/widgets/post_cooking_quick_note_sheet.dart';

class CookingModeView extends StatelessWidget {
  const CookingModeView({super.key});

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    final cubit = context.read<CookingModeCubit>();

    return BlocConsumer<CookingModeCubit, CookingModeState>(
      listenWhen: (prev, curr) =>
          (curr.errorMessage != null &&
              prev.errorMessage != curr.errorMessage) ||
          (curr.feedbackMessage != null &&
              prev.feedbackMessage != curr.feedbackMessage),
      listener: (context, state) async {
        if (state.errorMessage != null) {
          AppSnackBar.showError(context, message: state.errorMessage!);
        } else if (state.feedbackMessage != null) {
          AppSnackBar.showSuccess(context, message: state.feedbackMessage!);
          if (state.isCompleted) {
            final recipeName = state.recipe?.nameAr ?? '';
            final hasPantryItems = await cubit.hasPantryIngredientsForRecipe();
            if (hasPantryItems && context.mounted) {
              final shouldDeduct = await showAppWarningDialog(
                context,
                title: LocaleKeys.recipeDeductPantryTitle.tr(),
                message: LocaleKeys.recipeDeductPantryMessage.tr(
                  namedArgs: {'name': recipeName},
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
            if (context.mounted) {
              final quickNote = await PostCookingQuickNoteSheet.show(context);
              if (quickNote != null &&
                  quickNote.isNotEmpty &&
                  context.mounted) {
                final saved = await cubit.saveQuickNote(quickNote);
                if (saved && context.mounted) {
                  AppSnackBar.showSuccess(
                    context,
                    message: LocaleKeys.recipeQuickNoteSavedSuccess.tr(),
                  );
                }
              }
            }
            if (context.mounted) {
              Navigator.of(context).maybePop(true);
            }
          }
        }
      },
      builder: (context, state) {
        final recipe = state.recipe;
        if (recipe == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final currentNum = state.currentStepIndex + 1;

        return Scaffold(
          backgroundColor: context.scaffoldBg,
          body: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: EdgeInsetsDirectional.fromSTEB(16.w, 12.h, 16.w, 28.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Calm Top Bar
                  Row(
                    children: [
                      Material(
                        color: context.cardBg,
                        shape: CircleBorder(
                          side: BorderSide(color: context.cardBorder),
                        ),
                        child: InkWell(
                          onTap: () => Navigator.of(context).maybePop(),
                          customBorder: const CircleBorder(),
                          child: SizedBox(
                            width: 38.w,
                            height: 38.w,
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 16.sp,
                              color: context.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      const AppSizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              LocaleKeys.cookingModeTitle.tr(),
                              style: AppTextStyles.semiBold12.copyWith(
                                fontSize: 11.sp,
                                color: context.accentSecondary,
                              ),
                            ),
                            Text(
                              recipe.nameAr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.semiBold16.copyWith(
                                color: context.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const AppSizedBox(width: 8),
                      Container(
                        padding: EdgeInsetsDirectional.symmetric(
                          horizontal: 11.w,
                          vertical: 5.h,
                        ),
                        decoration: BoxDecoration(
                          color: context.oliveBadgeBg,
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                        child: Text(
                          LocaleKeys.cookingModeStepBadge.tr(
                            namedArgs: {
                              'current': '$currentNum',
                              'total': '${state.totalSteps}',
                            },
                          ),
                          style: AppTextStyles.semiBold12.copyWith(
                            fontSize: 11.sp,
                            color: context.oliveBadgeText,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const AppSizedBox(height: 16),

                  // 2. Thin Step Progress Bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(100.r),
                    child: Container(
                      height: 6.h,
                      color: context.containerSurface,
                      alignment: AlignmentDirectional.centerStart,
                      child: AnimatedFractionallySizedBox(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutCubic,
                        widthFactor: state.progress,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(100.r),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const AppSizedBox(height: 12),

                  // 3. Quick Step Selector Pills
                  Row(
                    children: List.generate(state.totalSteps, (idx) {
                      final isCurrent = idx == state.currentStepIndex;
                      final isDone = idx < state.currentStepIndex;

                      return Expanded(
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(
                            end: idx == state.totalSteps - 1 ? 0 : 6.w,
                          ),
                          child: InkWell(
                            onTap: () => cubit.goToStep(idx),
                            borderRadius: BorderRadius.circular(12.r),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: EdgeInsets.symmetric(vertical: 7.h),
                              decoration: BoxDecoration(
                                color: isCurrent
                                    ? AppColors.primary
                                    : isDone
                                        ? context.oliveBadgeBg
                                        : context.cardBg,
                                borderRadius: BorderRadius.circular(12.r),
                                border: isCurrent || isDone
                                    ? null
                                    : Border.all(color: context.cardBorder),
                              ),
                              child: Center(
                                child: Text(
                                  isDone ? '${idx + 1} ✓' : '${idx + 1}',
                                  style: AppTextStyles.semiBold12.copyWith(
                                    fontSize: 11.sp,
                                    color: isCurrent
                                        ? AppColors.onPrimary
                                        : isDone
                                            ? context.oliveBadgeText
                                            : context.textSecondary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const AppSizedBox(height: 16),

                  // 3.5. Personal Note Banner from Last Time (if any)
                  if (state.latestNote != null &&
                      state.latestNote!.trim().isNotEmpty) ...[
                    Container(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: 14.w,
                        vertical: 11.h,
                      ),
                      decoration: BoxDecoration(
                        color: context.softSurface,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: context.accentPrimary.withValues(alpha: 0.32),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.lightbulb_outline_rounded,
                            size: 18.sp,
                            color: context.accentPrimary,
                          ),
                          const AppSizedBox(width: 8),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text:
                                        '${LocaleKeys.cookingModeLastNotePrefix.tr()} ',
                                    style: AppTextStyles.semiBold12.copyWith(
                                      color: context.accentPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  TextSpan(
                                    text: state.latestNote!,
                                    style: AppTextStyles.regular12.copyWith(
                                      color: context.textPrimary,
                                      height: 1.45,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const AppSizedBox(height: 14),
                  ],

                  // 4. Active Step Hero Card
                  CookingStepCard(
                    stepNumber: currentNum,
                    stepMinutes: state.stepMinutes,
                    stepText: state.currentStepText,
                  ),
                  const AppSizedBox(height: 14),

                  // 5. Built-in Live Kitchen Timer Card
                  CookingTimerCard(
                    formattedTime: state.formattedTimer,
                    isRunning: state.isTimerRunning,
                    onToggleTap: () => cubit.toggleTimer(
                      timerFinishedMessage: LocaleKeys.cookingModeTimerDone.tr(),
                    ),
                    onResetTap: cubit.resetTimer,
                  ),
                  const AppSizedBox(height: 14),

                  // 6. Quick Reference Ingredients Strip
                  CookingIngredientsStrip(
                    ingredients: recipe.ingredients,
                    scaleFactor: state.scaleFactor,
                    servings: state.servings,
                  ),
                ],
              ),
            ),
          ),

          // 7. Sticky Bottom Step Controls
          bottomNavigationBar: Container(
            padding: EdgeInsetsDirectional.fromSTEB(16.w, 12.h, 16.w, 16.h),
            decoration: BoxDecoration(
              color: context.scaffoldBg.withValues(alpha: 0.96),
              border: Border(top: BorderSide(color: context.cardBorder)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  SizedBox(
                    width: 100.w,
                    child: AppButton(
                      text: LocaleKeys.cookingModePrevBtn.tr(),
                      height: 48.h,
                      fontSize: 13.sp,
                      backgroundColor: context.softSurface,
                      textColor: state.isFirstStep
                          ? context.textSecondary.withValues(alpha: 0.45)
                          : context.textPrimary,
                      borderColor: context.cardBorder,
                      onPressed: state.isFirstStep ? null : cubit.previousStep,
                    ),
                  ),
                  const AppSizedBox(width: 10),
                  Expanded(
                    child: AppButton(
                      text: state.isLastStep
                          ? LocaleKeys.cookingModeFinishBtn.tr()
                          : LocaleKeys.cookingModeNextBtn.tr(),
                      height: 48.h,
                      fontSize: 14.sp,
                      isLoading: state.isCompleting,
                      onPressed: state.isLastStep
                          ? () => cubit.finishCooking(
                                successMessage:
                                    LocaleKeys.cookingModeFinishSuccess.tr(
                                  namedArgs: {'name': recipe.nameAr},
                                ),
                              )
                          : cubit.nextStep,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
