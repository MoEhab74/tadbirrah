import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class MealBudgetSummaryCard extends StatelessWidget {
  final int weeklyTotalSpentEgp;
  final int averageMealCostEgp;
  final int compliancePercent;
  final bool isWithinBudget;

  const MealBudgetSummaryCard({
    super.key,
    required this.weeklyTotalSpentEgp,
    required this.averageMealCostEgp,
    required this.compliancePercent,
    required this.isWithinBudget,
  });

  @override
  Widget build(BuildContext context) {
    final ringColor = isWithinBudget
        ? (context.isDarkMode ? AppColors.tertiaryFixed : AppColors.tertiary)
        : context.accentPrimary;

    return Container(
      padding: EdgeInsetsDirectional.all(16.w),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: context.cardBorder),
      ),
      child: Row(
        children: [
          // Wallet icon box
          Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(
              color: context.highSurface,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Center(
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedWallet02,
                size: 21.sp,
                color: context.accentPrimary,
              ),
            ),
          ),
          const AppSizedBox(width: 12),

          // Weekly spend & average subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  LocaleKeys.mealHistoryWeeklySpent.tr(
                    namedArgs: {'amount': '$weeklyTotalSpentEgp'},
                  ),
                  style: AppTextStyles.semiBold14.copyWith(
                    color: context.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const AppSizedBox(height: 3),
                Text(
                  (isWithinBudget
                          ? LocaleKeys.mealHistoryAvgWithinBudget
                          : LocaleKeys.mealHistoryAvgOverBudget)
                      .tr(namedArgs: {'avg': '$averageMealCostEgp'}),
                  style: AppTextStyles.regular12.copyWith(
                    color: context.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const AppSizedBox(width: 10),

          // Circular budget progress ring
          SizedBox(
            width: 54.w,
            height: 54.w,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 54.w,
                  height: 54.w,
                  child: CircularProgressIndicator(
                    value: compliancePercent / 100,
                    strokeWidth: 4.5,
                    backgroundColor: context.highSurface,
                    color: ringColor,
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$compliancePercent%',
                      style: AppTextStyles.semiBold12.copyWith(
                        color: ringColor,
                        fontWeight: FontWeight.w700,
                        height: 1.0,
                      ),
                    ),
                    const AppSizedBox(height: 2),
                    Text(
                      LocaleKeys.mealHistoryBudgetLabel.tr(),
                      style: AppTextStyles.regular12.copyWith(
                        fontSize: 9.sp,
                        color: context.textSecondary,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
