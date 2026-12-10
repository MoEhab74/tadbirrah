import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_buttom.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class MealHistoryEmptyState extends StatelessWidget {
  const MealHistoryEmptyState({
    super.key,
    required this.onExploreTap,
  });

  final VoidCallback onExploreTap;

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;

    return Padding(
      padding: EdgeInsetsDirectional.only(top: 44.h, start: 12.w, end: 12.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Warm Layered Clay Illustration (Matching Favorites, Kitchen & Shopping)
          SizedBox(
            width: 210.w,
            height: 180.h,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 172.w,
                  height: 172.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.softSurface,
                    border: Border.all(color: context.cardBorder),
                  ),
                ),
                Container(
                  width: 124.w,
                  height: 124.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.highSurface,
                  ),
                ),
                Transform.rotate(
                  angle: -0.05,
                  child: Container(
                    width: 132.w,
                    padding: EdgeInsets.all(10.r),
                    decoration: BoxDecoration(
                      color: context.cardBg,
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border.all(color: context.cardBorder),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.roastedEspresso
                              .withValues(alpha: 0.08),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _MiniHistoryRow(
                          dotColor: AppColors.primary,
                          barWidth: 56.w,
                        ),
                        const AppSizedBox(height: 9),
                        _MiniHistoryRow(
                          dotColor: AppColors.tertiary,
                          barWidth: 46.w,
                        ),
                        const AppSizedBox(height: 9),
                        _MiniHistoryRow(
                          dotColor: AppColors.secondary,
                          barWidth: 50.w,
                        ),
                      ],
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: 14.h,
                  end: 22.w,
                  child: Container(
                    width: 44.w,
                    height: 44.w,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primaryFixed,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.16),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedCalendar03,
                        size: 20.sp,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const AppSizedBox(height: 24),

          Text(
            LocaleKeys.mealHistoryEmptyTitle.tr(),
            textAlign: TextAlign.center,
            style: AppTextStyles.semiBold20.copyWith(
              color: context.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const AppSizedBox(height: 8),
          Text(
            LocaleKeys.mealHistoryEmptySubtitle.tr(),
            textAlign: TextAlign.center,
            style: AppTextStyles.regular14.copyWith(
              color: context.textSecondary,
              height: 1.5,
            ),
          ),
          const AppSizedBox(height: 28),

          SizedBox(
            width: 240.w,
            child: AppButton(
              text: LocaleKeys.homeTodaySuggestions.tr(),
              height: 50.h,
              icon: HugeIcons.strokeRoundedChefHat,
              onPressed: onExploreTap,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniHistoryRow extends StatelessWidget {
  const _MiniHistoryRow({
    required this.dotColor,
    required this.barWidth,
  });

  final Color dotColor;
  final double barWidth;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10.w,
          height: 10.w,
          decoration: BoxDecoration(
            color: dotColor,
            shape: BoxShape.circle,
          ),
        ),
        const AppSizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 7.h,
              width: barWidth,
              decoration: BoxDecoration(
                color: context.containerSurface,
                borderRadius: BorderRadius.circular(100.r),
              ),
            ),
            const AppSizedBox(height: 4),
            Container(
              height: 5.h,
              width: barWidth * 0.6,
              decoration: BoxDecoration(
                color: context.softSurface,
                borderRadius: BorderRadius.circular(100.r),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
