import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/routing/app_routes.dart';
import 'package:tadbirrah/core/services/get_it_service.dart';
import 'package:tadbirrah/core/services/notification_scheduler_service.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/features/shopping_list/data/repos/shopping_repo.dart';

class FamilyTopBar extends StatelessWidget {
  const FamilyTopBar({
    super.key,
    required this.familyName,
    this.onNotificationsTap,
  });

  final String familyName;
  final VoidCallback? onNotificationsTap;

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    return Row(
      children: [
        Container(
          width: 42.w,
          height: 42.w,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: context.isDarkMode ? context.softSurface : AppColors.surface,
            shape: BoxShape.circle,
            border: Border.all(
              color: context.cardBorder,
            ),
          ),
          child: ClipOval(
            child: Image.asset(
              context.isDarkMode
                  ? 'assets/images/app_logo_dark.png'
                  : 'assets/images/app_logo_light.png',
              fit: BoxFit.cover,
            ),
          ),
        ),
        const AppSizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                LocaleKeys.topBarWelcome.tr(),
                style: AppTextStyles.semiBold12.copyWith(
                  color: context.accentSecondary,
                ),
              ),
              Text(
                familyName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.semiBold16.copyWith(
                  color: context.textPrimary,
                ),
              ),
            ],
          ),
        ),
        // Shopping List button with live item count badge
        ValueListenableBuilder<int>(
          valueListenable: getIt<ShoppingRepo>().itemsCountNotifier,
          builder: (context, count, _) {
            return Stack(
              clipBehavior: Clip.none,
              children: [
                InkWell(
                  onTap: () => context.push(AppRoutes.shoppingList),
                  borderRadius: BorderRadius.circular(100.r),
                  child: Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      color: context.cardBg,
                      shape: BoxShape.circle,
                      border: Border.all(color: context.cardBorder),
                    ),
                    child: Center(
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedShoppingBasket01,
                        size: 19.sp,
                        color: context.textPrimary,
                      ),
                    ),
                  ),
                ),
                if (count > 0)
                  PositionedDirectional(
                    top: -2.h,
                    end: -2.w,
                    child: Container(
                      constraints: BoxConstraints(
                        minWidth: 18.w,
                        minHeight: 18.w,
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(100.r),
                        border: Border.all(
                          color: context.scaffoldBg,
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          count > 9 ? '9+' : '$count',
                          style: AppTextStyles.semiBold12.copyWith(
                            fontSize: 10.sp,
                            color: AppColors.onPrimary,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const AppSizedBox(width: 8),
        // Notification Center button with live expiring-items badge
        ValueListenableBuilder<int>(
          valueListenable:
              getIt<NotificationSchedulerService>().alertsCountNotifier,
          builder: (context, alertCount, _) {
            return Stack(
              clipBehavior: Clip.none,
              children: [
                InkWell(
                  onTap: onNotificationsTap ??
                      () => context.push(AppRoutes.notifications),
                  borderRadius: BorderRadius.circular(100.r),
                  child: Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      color: context.cardBg,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: context.cardBorder,
                      ),
                    ),
                    child: Center(
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedNotification02,
                        size: 20.sp,
                        color: context.textPrimary,
                      ),
                    ),
                  ),
                ),
                if (alertCount > 0)
                  PositionedDirectional(
                    top: -2.h,
                    end: -2.w,
                    child: Container(
                      constraints: BoxConstraints(
                        minWidth: 18.w,
                        minHeight: 18.w,
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        borderRadius: BorderRadius.circular(100.r),
                        border: Border.all(
                          color: context.scaffoldBg,
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          alertCount > 9 ? '9+' : '$alertCount',
                          style: AppTextStyles.semiBold12.copyWith(
                            fontSize: 10.sp,
                            color: AppColors.onPrimary,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
