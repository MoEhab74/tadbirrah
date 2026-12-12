import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/features/kitchen/data/models/pantry_item_model.dart';

class CookedTodayBanner extends StatelessWidget {
  const CookedTodayBanner({
    super.key,
    required this.recipeName,
    this.leftoverExpiringItems = const [],
    this.onOpenKitchenTap,
  });

  final String recipeName;
  final List<PantryItemModel> leftoverExpiringItems;
  final VoidCallback? onOpenKitchenTap;

  String _expiryStatusText(PantryItemModel item) {
    final days = item.daysUntilExpiry() ?? 0;
    if (days <= 0) return LocaleKeys.notificationsExpiryToday.tr();
    if (days == 1) return LocaleKeys.notificationsExpiryTomorrow.tr();
    return LocaleKeys.notificationsExpiryDaysLeft.tr(
      namedArgs: {'days': '$days'},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.all(16.r),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: (context.isDarkMode
                  ? AppColors.tertiaryFixedDim
                  : AppColors.tertiary)
              .withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: context.oliveBadgeBg,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.restaurant_rounded,
                  size: 20.sp,
                  color: context.oliveBadgeText,
                ),
              ),
              const AppSizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      LocaleKeys.notificationsCookedTodayTitle.tr(),
                      style: AppTextStyles.semiBold14.copyWith(
                        color: context.textPrimary,
                      ),
                    ),
                    const AppSizedBox(height: 2),
                    Text(
                      LocaleKeys.notificationsCookedTodaySubtitle.tr(
                        namedArgs: {'recipe': recipeName},
                      ),
                      style: AppTextStyles.regular12.copyWith(
                        fontSize: 11.sp,
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (leftoverExpiringItems.isNotEmpty) ...[
            const AppSizedBox(height: 12),
            Divider(color: context.subtleDivider, height: 1),
            const AppSizedBox(height: 10),
            ...leftoverExpiringItems.map(
              (item) => Padding(
                padding: EdgeInsetsDirectional.only(bottom: 6.h),
                child: InkWell(
                  onTap: onOpenKitchenTap,
                  borderRadius: BorderRadius.circular(12.r),
                  child: Container(
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: 10.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: context.softSurface,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.lightbulb_outline_rounded,
                          size: 15.sp,
                          color: context.accentPrimary,
                        ),
                        const AppSizedBox(width: 8),
                        Expanded(
                          child: Text(
                            LocaleKeys.notificationsLeftoverExpiringHint.tr(
                              namedArgs: {
                                'item': item.displayName,
                                'quantity': item.formattedQuantity,
                                'status': _expiryStatusText(item),
                              },
                            ),
                            style: AppTextStyles.regular12.copyWith(
                              fontSize: 11.sp,
                              color: context.textPrimary,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 12.sp,
                          color: context.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
