import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class CookingTimerCard extends StatelessWidget {
  final String formattedTime;
  final bool isRunning;
  final VoidCallback onToggleTap;
  final VoidCallback onResetTap;

  const CookingTimerCard({
    super.key,
    required this.formattedTime,
    required this.isRunning,
    required this.onToggleTap,
    required this.onResetTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.all(16.w),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: isRunning
              ? context.accentPrimary.withValues(alpha: 0.45)
              : context.cardBorder,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42.w,
            height: 42.w,
            decoration: BoxDecoration(
              color: context.highSurface,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Center(
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedTimer02,
                size: 21.sp,
                color: context.accentPrimary,
              ),
            ),
          ),
          const AppSizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  LocaleKeys.cookingModeTimerLabel.tr(),
                  style: AppTextStyles.regular12.copyWith(
                    color: context.textSecondary,
                  ),
                ),
                const AppSizedBox(height: 2),
                Text(
                  formattedTime,
                  style: AppTextStyles.bold22.copyWith(
                    color: context.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: onToggleTap,
            borderRadius: BorderRadius.circular(12.r),
            child: Container(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: 16.w,
                vertical: 9.h,
              ),
              decoration: BoxDecoration(
                color: isRunning ? AppColors.tertiary : AppColors.primary,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                isRunning
                    ? LocaleKeys.cookingModeTimerPause.tr()
                    : LocaleKeys.cookingModeTimerStart.tr(),
                style: AppTextStyles.semiBold12.copyWith(
                  color: AppColors.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const AppSizedBox(width: 8),
          InkWell(
            onTap: onResetTap,
            borderRadius: BorderRadius.circular(12.r),
            child: Container(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: 12.w,
                vertical: 9.h,
              ),
              decoration: BoxDecoration(
                color: context.softSurface,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: context.cardBorder),
              ),
              child: Text(
                LocaleKeys.cookingModeTimerReset.tr(),
                style: AppTextStyles.semiBold12.copyWith(
                  color: context.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
