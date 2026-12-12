import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class AllClearBanner extends StatelessWidget {
  const AllClearBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.all(16.r),
      decoration: BoxDecoration(
        color: context.oliveBadgeBg,
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_rounded,
            size: 24.sp,
            color: context.oliveBadgeText,
          ),
          const AppSizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  LocaleKeys.notificationsAllClearTitle.tr(),
                  style: AppTextStyles.semiBold14.copyWith(
                    color: context.oliveBadgeText,
                  ),
                ),
                const AppSizedBox(height: 2),
                Text(
                  LocaleKeys.notificationsAllClearSubtitle.tr(),
                  style: AppTextStyles.regular12.copyWith(
                    fontSize: 11.sp,
                    color: context.oliveBadgeText.withValues(alpha: 0.9),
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
