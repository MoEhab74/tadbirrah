import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class SmartKitchenTipCard extends StatelessWidget {
  const SmartKitchenTipCard({super.key});

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    return Container(
      padding: EdgeInsetsDirectional.all(16.r),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: context.cardBorder,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color: context.highSurface,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedSparkles,
                size: 18.sp,
                color: context.accentPrimary,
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
                        color: context.textPrimary,
                      ),
                    ),
                    const AppSizedBox(width: 8),
                    Container(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: 8.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: context.highSurface,
                        borderRadius: BorderRadius.circular(100.r),
                      ),
                      child: Text(
                        LocaleKeys.kitchenSmartTipBadge.tr(),
                        style: AppTextStyles.semiBold12.copyWith(
                          fontSize: 10.sp,
                          color: context.accentPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const AppSizedBox(height: 6),
                Text(
                  LocaleKeys.kitchenSmartTipBody.tr(),
                  style: AppTextStyles.regular12.copyWith(
                    color: context.textSecondary,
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
