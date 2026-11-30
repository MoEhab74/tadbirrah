import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class CookableRecipesBanner extends StatelessWidget {
  const CookableRecipesBanner({
    super.key,
    required this.cookableRecipesCount,
    required this.onShowRecipesTap,
  });

  final int cookableRecipesCount;
  final VoidCallback onShowRecipesTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsetsDirectional.all(16.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42.w,
            height: 42.w,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedSpoonAndFork,
                color: AppColors.onPrimary,
                size: 20.sp,
              ),
            ),
          ),
          const AppSizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'بمكوناتك الحالية',
                  style: AppTextStyles.semiBold12.copyWith(
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.onSurface,
                  ),
                ),
                const AppSizedBox(height: 2),
                Text(
                  'تقدري تعملي $cookableRecipesCount وصفات مصرية كاملة',
                  style: AppTextStyles.semiBold14.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const AppSizedBox(width: 10),
          GestureDetector(
            onTap: onShowRecipesTap,
            child: Container(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: 14.w,
                vertical: 10.h,
              ),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.backgroundDark
                    : AppColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: AppColors.outlineVariant.withValues(alpha: 0.4),
                ),
              ),
              child: Text(
                'شوفي الوصفات',
                textAlign: TextAlign.center,
                style: AppTextStyles.semiBold12.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
