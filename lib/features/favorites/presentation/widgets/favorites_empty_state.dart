import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/widgets/app_buttom.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class FavoritesEmptyState extends StatelessWidget {
  const FavoritesEmptyState({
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
          // Warm Illustration (Layered clay rings + mini recipe card with heart)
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
                    color: AppColors.surfaceContainerLow,
                    border: Border.all(
                      color: AppColors.outlineVariant.withValues(alpha: 0.35),
                    ),
                  ),
                ),
                Container(
                  width: 124.w,
                  height: 124.w,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surfaceContainerHigh,
                  ),
                ),
                Transform.rotate(
                  angle: -0.06,
                  child: Container(
                    width: 126.w,
                    padding: EdgeInsets.all(6.r),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border.all(
                        color: AppColors.outlineVariant.withValues(alpha: 0.5),
                      ),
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12.r),
                          child: Image.asset(
                            'assets/images/meal.png',
                            height: 68.h,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const AppSizedBox(height: 8),
                        Container(
                          height: 8.h,
                          width: 82.w,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(100.r),
                          ),
                        ),
                        const AppSizedBox(height: 5),
                        Container(
                          height: 6.h,
                          width: 54.w,
                          decoration: BoxDecoration(
                            color: AppColors.tertiaryFixed
                                .withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(100.r),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: 14.h,
                  end: 24.w,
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
                          color: AppColors.error.withValues(alpha: 0.16),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(
                        Icons.favorite_rounded,
                        size: 22.sp,
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const AppSizedBox(height: 24),

          Text(
            LocaleKeys.favoritesEmptyTitle.tr(),
            textAlign: TextAlign.center,
            style: AppTextStyles.semiBold20.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const AppSizedBox(height: 8),
          Text(
            LocaleKeys.favoritesEmptySubtitle.tr(),
            textAlign: TextAlign.center,
            style: AppTextStyles.regular14.copyWith(
              color: AppColors.onSurfaceVariant,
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
