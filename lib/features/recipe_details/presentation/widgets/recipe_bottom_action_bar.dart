import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class RecipeBottomActionBar extends StatelessWidget {
  final bool isCookedToday;
  final bool isLoggingMeal;
  final VoidCallback onCookedTodayTap;
  final VoidCallback onStartCookingTap;

  const RecipeBottomActionBar({
    super.key,
    required this.isCookedToday,
    required this.isLoggingMeal,
    required this.onCookedTodayTap,
    required this.onStartCookingTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(16.w, 12.h, 16.w, 16.h),
      decoration: BoxDecoration(
        color: context.scaffoldBg.withValues(alpha: 0.96),
        border: Border(
          top: BorderSide(color: context.cardBorder),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Secondary button: Cooked Today
            OutlinedButton(
              onPressed: (isCookedToday || isLoggingMeal)
                  ? null
                  : onCookedTodayTap,
              style: OutlinedButton.styleFrom(
                backgroundColor: isCookedToday
                    ? context.oliveBadgeBg
                    : context.softSurface,
                foregroundColor: isCookedToday
                    ? context.oliveBadgeText
                    : context.accentPrimary,
                disabledBackgroundColor: context.oliveBadgeBg,
                disabledForegroundColor: context.oliveBadgeText,
                side: BorderSide(
                  color: isCookedToday
                      ? Colors.transparent
                      : context.cardBorder,
                ),
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: 14.w,
                  vertical: 14.h,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
              child: isLoggingMeal
                  ? SizedBox(
                      width: 16.w,
                      height: 16.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: context.accentPrimary,
                      ),
                    )
                  : Text(
                      isCookedToday
                          ? LocaleKeys.recipeCookedTodayDone.tr()
                          : LocaleKeys.recipeCookedTodayBtn.tr(),
                      style: AppTextStyles.semiBold12.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isCookedToday
                            ? context.oliveBadgeText
                            : context.accentPrimary,
                      ),
                    ),
            ),
            const AppSizedBox(width: 10),

            // Primary CTA: Start Cooking Now
            Expanded(
              child: ElevatedButton(
                onPressed: onStartCookingTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
                child: Text(
                  LocaleKeys.recipeStartCookingBtn.tr(),
                  style: AppTextStyles.semiBold14.copyWith(
                    color: AppColors.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
