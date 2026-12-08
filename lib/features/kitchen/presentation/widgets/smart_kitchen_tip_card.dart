import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class SmartKitchenTipCard extends StatelessWidget {
  const SmartKitchenTipCard({super.key});

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    return Container(
      padding: EdgeInsetsDirectional.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: const BoxDecoration(
              color: AppColors.surfaceContainerHigh,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedSparkles,
                size: 18.sp,
                color: AppColors.primary,
              ),
            ),
          ),
          const AppSizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      LocaleKeys.kitchenSmartTipTitle.tr(),
                      style: AppTextStyles.semiBold14.copyWith(
                        color: AppColors.onSurface,
                      ),
                    ),
                    const AppSizedBox(width: 8),
                    Container(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: 8.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(100.r),
                      ),
                      child: Text(
                        LocaleKeys.kitchenSmartTipBadge.tr(),
                        style: AppTextStyles.semiBold12.copyWith(
                          fontSize: 10.sp,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const AppSizedBox(height: 6),
                Text(
                  LocaleKeys.kitchenSmartTipBody.tr(),
                  style: AppTextStyles.regular12.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
