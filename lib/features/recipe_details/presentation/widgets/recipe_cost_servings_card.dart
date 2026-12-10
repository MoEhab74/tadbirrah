import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class RecipeCostServingsCard extends StatelessWidget {
  final int missingCostEgp;
  final int savedCostEgp;
  final int availableCount;
  final int totalCount;
  final int servings;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const RecipeCostServingsCard({
    super.key,
    required this.missingCostEgp,
    required this.savedCostEgp,
    required this.availableCount,
    required this.totalCount,
    required this.servings,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.all(16.w),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: context.cardBorder),
      ),
      child: Column(
        children: [
          // Top row: Missing cost + Saved from pantry + Available ratio badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      LocaleKeys.recipeMissingCostTitle.tr(),
                      style: AppTextStyles.regular12.copyWith(
                        color: context.textSecondary,
                      ),
                    ),
                    const AppSizedBox(height: 4),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6.w,
                      runSpacing: 2.h,
                      children: [
                        Text(
                          LocaleKeys.recipeEgpAmount.tr(
                            namedArgs: {'amount': '$missingCostEgp'},
                          ),
                          style: AppTextStyles.semiBold20.copyWith(
                            color: context.accentPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (savedCostEgp > 0)
                          Text(
                            LocaleKeys.recipeSavedFromPantry.tr(
                              namedArgs: {'amount': '$savedCostEgp'},
                            ),
                            style: AppTextStyles.semiBold12.copyWith(
                              color: context.oliveBadgeText,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const AppSizedBox(width: 8),
              Container(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: 10.w,
                  vertical: 5.h,
                ),
                decoration: BoxDecoration(
                  color: context.oliveBadgeBg,
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: Text(
                  LocaleKeys.recipeAvailableRatio.tr(
                    namedArgs: {
                      'available': '$availableCount',
                      'total': '$totalCount',
                    },
                  ),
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

          // Bottom row: Dynamic Servings Stepper
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      LocaleKeys.recipeServingsTitle.tr(),
                      style: AppTextStyles.semiBold14.copyWith(
                        color: context.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const AppSizedBox(height: 2),
                    Text(
                      LocaleKeys.recipeServingsSubtitle.tr(),
                      style: AppTextStyles.regular12.copyWith(
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const AppSizedBox(width: 10),
              Container(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: 6.w,
                  vertical: 4.h,
                ),
                decoration: BoxDecoration(
                  color: context.softSurface,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: context.cardBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _StepperButton(
                      icon: Icons.add_rounded,
                      isPrimary: true,
                      onTap: onIncrement,
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      child: Text(
                        LocaleKeys.recipeServingsCount.tr(
                          namedArgs: {'count': '$servings'},
                        ),
                        style: AppTextStyles.semiBold14.copyWith(
                          color: context.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    _StepperButton(
                      icon: Icons.remove_rounded,
                      isPrimary: false,
                      onTap: onDecrement,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final bool isPrimary;
  final VoidCallback onTap;

  const _StepperButton({
    required this.icon,
    required this.isPrimary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9.r),
      child: Container(
        width: 30.w,
        height: 30.w,
        decoration: BoxDecoration(
          color: isPrimary ? AppColors.primary : context.cardBg,
          borderRadius: BorderRadius.circular(9.r),
          border: isPrimary ? null : Border.all(color: context.cardBorder),
        ),
        child: Icon(
          icon,
          size: 16.sp,
          color: isPrimary ? AppColors.onPrimary : context.textPrimary,
        ),
      ),
    );
  }
}
