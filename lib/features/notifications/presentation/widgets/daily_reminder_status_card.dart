import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class DailyReminderStatusCard extends StatelessWidget {
  const DailyReminderStatusCard({
    super.key,
    required this.isEnabled,
    required this.formattedTime,
    required this.onManageTap,
  });

  final bool isEnabled;
  final String formattedTime;
  final VoidCallback onManageTap;

  @override
  Widget build(BuildContext context) {
    final statusColor = isEnabled
        ? (context.isDarkMode ? AppColors.tertiaryFixedDim : AppColors.tertiary)
        : context.textSecondary;

    return Container(
      padding: EdgeInsetsDirectional.all(14.r),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: context.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              isEnabled
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_off_rounded,
              size: 20.sp,
              color: statusColor,
            ),
          ),
          const AppSizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEnabled
                      ? LocaleKeys.notificationsReminderActive.tr()
                      : LocaleKeys.notificationsReminderPaused.tr(),
                  style: AppTextStyles.semiBold14.copyWith(
                    color: context.textPrimary,
                  ),
                ),
                const AppSizedBox(height: 2),
                Text(
                  isEnabled
                      ? LocaleKeys.familyDailyReminderTime.tr(
                          namedArgs: {'time': formattedTime},
                        )
                      : LocaleKeys.notificationsReminderPausedHint.tr(),
                  style: AppTextStyles.regular12.copyWith(
                    fontSize: 11.sp,
                    color: context.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const AppSizedBox(width: 8),
          TextButton(
            onPressed: onManageTap,
            style: TextButton.styleFrom(
              foregroundColor: context.accentPrimary,
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: 10.w,
                vertical: 6.h,
              ),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              LocaleKeys.notificationsManageSettings.tr(),
              style: AppTextStyles.semiBold12.copyWith(
                color: context.accentPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
