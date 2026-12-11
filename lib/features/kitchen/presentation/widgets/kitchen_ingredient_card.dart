import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class KitchenIngredientCard extends StatelessWidget {
  const KitchenIngredientCard({
    super.key,
    required this.name,
    required this.category,
    required this.storageLocation,
    required this.quantityText,
    required this.icon,
    this.expiryDate,
    this.onIncrement,
    this.onDecrement,
    this.onDelete,
  });

  final String name;
  final String category;
  final String storageLocation;
  final String quantityText;
  final List<List<dynamic>> icon;
  final DateTime? expiryDate;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback? onDelete;

  int? get _daysUntilExpiry {
    if (expiryDate == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final exp = DateTime(expiryDate!.year, expiryDate!.month, expiryDate!.day);
    return exp.difference(today).inDays;
  }

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    final days = _daysUntilExpiry;
    final isExpired = days != null && days < 0;
    final isUrgent = days != null && days >= 0 && days <= 3;
    final showExpiryBadge = isExpired || isUrgent;
    final errorAccent =
        context.isDarkMode ? AppColors.errorContainer : AppColors.error;

    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(12.w, 12.h, 12.w, 12.h),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: isExpired
              ? errorAccent.withValues(alpha: 0.45)
              : isUrgent
                  ? context.accentPrimary.withValues(alpha: 0.45)
                  : context.cardBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Row 1: Icon + Name & Category/Location + Delete button
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  color: context.highSurface,
                  borderRadius: BorderRadius.circular(13.r),
                ),
                alignment: Alignment.center,
                child: HugeIcon(
                  icon: icon,
                  size: 20.sp,
                  color: context.accentPrimary,
                ),
              ),
              const AppSizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.semiBold14.copyWith(
                        color: context.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const AppSizedBox(height: 4),
                    Text(
                      showExpiryBadge
                          ? '${LocaleKeys.translateCategory(category)}  •  ${LocaleKeys.translateStorageLocation(storageLocation)}'
                          : LocaleKeys.translateCategory(category),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.regular12.copyWith(
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const AppSizedBox(width: 8),
              Material(
                color: context.softSurface,
                borderRadius: BorderRadius.circular(10.r),
                child: InkWell(
                  onTap: onDelete,
                  borderRadius: BorderRadius.circular(10.r),
                  child: SizedBox(
                    width: 34.w,
                    height: 34.w,
                    child: Center(
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedDelete02,
                        size: 17.sp,
                        color: AppColors.outline,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const AppSizedBox(height: 10),
          Divider(
            height: 1,
            color: context.subtleDivider,
          ),
          const AppSizedBox(height: 10),

          // Row 2: Expiry alert (or Storage location chip) + Quantity Stepper
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: showExpiryBadge
                    ? Container(
                        padding: EdgeInsetsDirectional.symmetric(
                          horizontal: 10.w,
                          vertical: 5.h,
                        ),
                        decoration: BoxDecoration(
                          color: isExpired
                              ? errorAccent.withValues(alpha: 0.14)
                              : context.accentPrimary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isExpired
                                  ? Icons.warning_amber_rounded
                                  : Icons.schedule_rounded,
                              size: 13.sp,
                              color: isExpired
                                  ? errorAccent
                                  : context.accentPrimary,
                            ),
                            const AppSizedBox(width: 5),
                            Flexible(
                              child: Text(
                                isExpired
                                    ? LocaleKeys.kitchenExpiryExpired.tr()
                                    : days == 0
                                        ? LocaleKeys.kitchenExpiryToday.tr()
                                        : days == 1
                                            ? LocaleKeys.kitchenExpiryTomorrow
                                                .tr()
                                            : LocaleKeys.kitchenExpiryInDays.tr(
                                                namedArgs: {'days': '$days'},
                                              ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.semiBold12.copyWith(
                                  fontSize: 11.sp,
                                  color: isExpired
                                      ? errorAccent
                                      : context.accentPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : Container(
                        padding: EdgeInsetsDirectional.symmetric(
                          horizontal: 10.w,
                          vertical: 5.h,
                        ),
                        decoration: BoxDecoration(
                          color: context.softSurface,
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                        child: Text(
                          LocaleKeys.translateStorageLocation(storageLocation),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.semiBold12.copyWith(
                            fontSize: 11.sp,
                            color: context.accentSecondary,
                          ),
                        ),
                      ),
              ),
              const AppSizedBox(width: 10),
              Container(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: 4.w,
                  vertical: 2.h,
                ),
                decoration: BoxDecoration(
                  color: context.softSurface,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: context.cardBorder,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: onIncrement,
                        borderRadius: BorderRadius.circular(8.r),
                        child: SizedBox(
                          width: 30.w,
                          height: 30.w,
                          child: Center(
                            child: Icon(
                              Icons.add_rounded,
                              size: 18.sp,
                              color: context.accentPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsetsDirectional.symmetric(horizontal: 6.w),
                      child: Text(
                        quantityText,
                        style: AppTextStyles.semiBold12.copyWith(
                          color: context.textPrimary,
                        ),
                      ),
                    ),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: onDecrement,
                        borderRadius: BorderRadius.circular(8.r),
                        child: SizedBox(
                          width: 30.w,
                          height: 30.w,
                          child: Center(
                            child: Icon(
                              Icons.remove_rounded,
                              size: 18.sp,
                              color: context.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
