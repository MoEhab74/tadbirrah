import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/services/notification_scheduler_service.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';


class ExpiryAlertTile extends StatelessWidget {
  const ExpiryAlertTile({
    super.key,
    required this.alert,
    required this.onTap,
    required this.onDismiss,
    this.cookedToday = false,
  });

  final ExpiryRescueAlert alert;
  final VoidCallback onTap;
  final VoidCallback onDismiss;
  final bool cookedToday;

  @override
  Widget build(BuildContext context) {
    final item = alert.item;
    final days = item.daysUntilExpiry() ?? 0;
    final isExpired = item.isExpired;

    final badgeColor = isExpired
        ? (context.isDarkMode ? AppColors.errorContainer : AppColors.error)
        : (context.isDarkMode ? AppColors.primaryContainer : AppColors.primary);

    final statusLabel = isExpired
        ? LocaleKeys.notificationsExpiryExpired.tr()
        : days == 0
            ? LocaleKeys.notificationsExpiryToday.tr()
            : days == 1
                ? LocaleKeys.notificationsExpiryTomorrow.tr()
                : LocaleKeys.notificationsExpiryDaysLeft.tr(
                    namedArgs: {'days': '$days'},
                  );

    final rescue = alert.rescueRecipe;
    final bool isPostLunchToday = cookedToday && !isExpired && days == 0;
    final bool hasActionableRecipe = !isExpired && !isPostLunchToday && rescue != null;

    final String subtitleText;
    if (isExpired) {
      subtitleText = LocaleKeys.notificationsCheckInKitchen.tr();
    } else if (isPostLunchToday) {
      subtitleText = LocaleKeys.notificationsRescueDinnerOrFreeze.tr();
    } else if (rescue != null) {
      subtitleText = cookedToday
          ? LocaleKeys.notificationsRescueForTomorrow.tr(
              namedArgs: {'recipe': rescue.recipe.nameAr},
            )
          : LocaleKeys.notificationsRescueWithRecipe.tr(
              namedArgs: {'recipe': rescue.recipe.nameAr},
            );
    } else {
      subtitleText = LocaleKeys.notificationsCheckInKitchen.tr();
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18.r),
      child: Container(
        padding: EdgeInsetsDirectional.all(14.r),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(
            color: badgeColor.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                isExpired ? Icons.warning_amber_rounded : Icons.eco_rounded,
                size: 20.sp,
                color: badgeColor,
              ),
            ),
            const AppSizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          item.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.semiBold14.copyWith(
                            color: context.textPrimary,
                          ),
                        ),
                      ),
                      const AppSizedBox(width: 8),
                      Container(
                        padding: EdgeInsetsDirectional.symmetric(
                          horizontal: 8.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                        child: Text(
                          statusLabel,
                          style: AppTextStyles.semiBold12.copyWith(
                            fontSize: 10.sp,
                            color: badgeColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const AppSizedBox(height: 4),
                  Text(
                    subtitleText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.regular12.copyWith(
                      color: hasActionableRecipe
                          ? context.accentPrimary
                          : context.textSecondary,
                      fontWeight: hasActionableRecipe
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onDismiss,
              padding: EdgeInsets.zero,
              constraints: BoxConstraints(minWidth: 32.w, minHeight: 32.w),
              visualDensity: VisualDensity.compact,
              icon: Icon(
                Icons.close_rounded,
                size: 18.sp,
                color: context.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}