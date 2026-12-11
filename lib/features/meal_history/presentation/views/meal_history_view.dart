import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:tadbirrah/core/functions/animated_snack_bar.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/routing/app_routes.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_offline_widget.dart';
import 'package:tadbirrah/core/widgets/app_shimmer.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/features/meal_history/presentation/manager/cubit/meal_history_cubit.dart';
import 'package:tadbirrah/features/meal_history/presentation/widgets/meal_budget_summary_card.dart';
import 'package:tadbirrah/features/meal_history/presentation/widgets/meal_history_card.dart';
import 'package:tadbirrah/features/meal_history/presentation/widgets/meal_history_empty_state.dart';

class MealHistoryView extends StatelessWidget {
  const MealHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    final cubit = context.read<MealHistoryCubit>();

    return BlocConsumer<MealHistoryCubit, MealHistoryState>(
      listenWhen: (prev, curr) =>
          curr.errorMessage != null &&
          prev.errorMessage != curr.errorMessage &&
          curr.logs.isNotEmpty,
      listener: (context, state) {
        if (state.errorMessage != null) {
          AppSnackBar.showError(context, message: state.errorMessage!);
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: context.scaffoldBg,
          body: SafeArea(
            bottom: false,
            child: RefreshIndicator(
              onRefresh: cubit.loadMealHistory,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsetsDirectional.fromSTEB(16.w, 12.h, 16.w, 32.h),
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
                        const AppSizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                LocaleKeys.mealHistoryTitle.tr(),
                                style: AppTextStyles.semiBold20.copyWith(
                                  color: context.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                LocaleKeys.mealHistorySubtitle.tr(),
                                style: AppTextStyles.regular12.copyWith(
                                  color: context.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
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
                            LocaleKeys.mealHistoryLast7Days.tr(),
                            style: AppTextStyles.semiBold12.copyWith(
                              color: context.oliveBadgeText,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      child: Divider(height: 1, color: context.subtleDivider),
                    ),

                    // 2. Body States
                    if (state.status == MealHistoryStatus.loading &&
                        state.logs.isEmpty)
                      const KitchenListSkeleton()
                    else if (state.status == MealHistoryStatus.failure &&
                        state.logs.isEmpty)
                      AppOfflineWidget(
                        subtitle: LocaleKeys.mealHistoryOfflineSubtitle.tr(),
                        onRetry: cubit.loadMealHistory,
                      )
                    else if (state.logs.isEmpty)
                      MealHistoryEmptyState(
                        onExploreTap: () {
                          Navigator.of(context).popUntil((r) => r.isFirst);
                          context.go(AppRoutes.home);
                        },
                      )
                    else ...[
                      // Weekly Budget Summary Card
                      MealBudgetSummaryCard(
                        weeklyTotalSpentEgp: state.weeklyTotalSpentEgp,
                        averageMealCostEgp: state.averageMealCostEgp,
                        compliancePercent: state.budgetCompliancePercent,
                        isWithinBudget: state.isWithinBudget,
                      ),
                      const AppSizedBox(height: 14),

                      // Smart Insight Strip
                      Container(
                        padding: EdgeInsetsDirectional.symmetric(
                          horizontal: 14.w,
                          vertical: 11.h,
                        ),
                        decoration: BoxDecoration(
                          color: context.softSurface,
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(color: context.cardBorder),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 8.w,
                              height: 8.w,
                              margin: EdgeInsetsDirectional.only(top: 5.h),
                              decoration: const BoxDecoration(
                                color: AppColors.tertiary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const AppSizedBox(width: 10),
                            Expanded(
                              child: Text(
                                LocaleKeys.mealHistorySmartInsight.tr(),
                                style: AppTextStyles.regular12.copyWith(
                                  color: context.textSecondary,
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const AppSizedBox(height: 18),

                      // Section Header
                      Padding(
                        padding: EdgeInsetsDirectional.only(start: 4.w),
                        child: Text(
                          LocaleKeys.mealHistoryLoggedMealsHeader.tr(),
                          style: AppTextStyles.semiBold14.copyWith(
                            color: context.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const AppSizedBox(height: 10),

                      // Logged Meals Timeline
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: state.logs.length,
                        separatorBuilder: (_, __) =>
                            const AppSizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final log = state.logs[index];
                          return MealHistoryCard(
                            log: log,
                            familySize: state.familySize,
                            hasNote: state.recipeIdsWithNotes
                                .contains(log.recipe.id),
                            onViewTap: () => context.push(
                              AppRoutes.recipeDetails,
                              extra: log.recipe,
                            ),
                            onDeleteTap: () => cubit.deleteMealLog(log.id),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
