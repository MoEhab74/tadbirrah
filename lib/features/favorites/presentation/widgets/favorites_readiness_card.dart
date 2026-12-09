import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class FavoritesReadinessCard extends StatelessWidget {
  const FavoritesReadinessCard({
    super.key,
    required this.readyCount,
    required this.totalCount,
    required this.readinessPercent,
  });

  final int readyCount;
  final int totalCount;
  final int readinessPercent;

  String get _subtitle {
    if (readyCount == 0) {
      return LocaleKeys.favoritesReadinessNone.tr();
    }
    if (readyCount == totalCount) {
      return LocaleKeys.favoritesReadinessAll.tr();
    }
    return LocaleKeys.favoritesReadinessPartial.tr(
      namedArgs: {'ready': '$readyCount', 'total': '$totalCount'},
    );
  }

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    return Container(
      padding: EdgeInsetsDirectional.symmetric(horizontal: 14.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: context.cardBorder,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: context.highSurface,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Center(
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedRefrigerator,
                size: 20.sp,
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
                  LocaleKeys.favoritesReadinessTitle.tr(),
                  style: AppTextStyles.semiBold14.copyWith(
                    color: context.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const AppSizedBox(height: 3),
                Text(
                  _subtitle,
                  style: AppTextStyles.regular12.copyWith(
                    color: context.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const AppSizedBox(width: 12),
          SizedBox(
            width: 58.w,
            height: 58.w,
            child: Stack(
              fit: StackFit.expand,
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: (readinessPercent / 100).clamp(0.0, 1.0),
                  strokeWidth: 5.w,
                  strokeCap: StrokeCap.round,
                  backgroundColor: context.highSurface,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    context.isDarkMode
                        ? AppColors.tertiaryFixedDim
                        : AppColors.tertiary,
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$readinessPercent٪',
                      style: AppTextStyles.semiBold12.copyWith(
                        color: context.isDarkMode
                            ? AppColors.tertiaryFixedDim
                            : AppColors.tertiary,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      LocaleKeys.favoritesReadyLabel.tr(),
                      style: AppTextStyles.regular12.copyWith(
                        fontSize: 10.sp,
                        color: context.textSecondary,
                        height: 1.1,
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
