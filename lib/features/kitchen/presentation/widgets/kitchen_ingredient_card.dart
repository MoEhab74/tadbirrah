import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class KitchenIngredientCard extends StatelessWidget {
  const KitchenIngredientCard({
    super.key,
    required this.name,
    required this.category,
    required this.storageLocation,
    required this.quantityText,
    required this.icon,
    this.onIncrement,
    this.onDecrement,
    this.onDelete,
  });

  final String name;
  final String category;
  final String storageLocation;
  final String quantityText;
  final List<List<dynamic>> icon;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    return Container(
      padding: EdgeInsetsDirectional.symmetric(horizontal: 12.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 50.w,
            height: 50.w,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(14.r),
            ),
            alignment: Alignment.center,
            child: HugeIcon(
              icon: icon,
              size: 22.sp,
              color: AppColors.primary,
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
                    color: AppColors.onSurface,
                  ),
                ),
                const AppSizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: 8.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        LocaleKeys.translateStorageLocation(storageLocation),
                        style: AppTextStyles.semiBold12.copyWith(
                          fontSize: 10.sp,
                          color: AppColors.secondary,
                        ),
                      ),
                    ),
                    const AppSizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '• ${LocaleKeys.translateCategory(category)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.regular12.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const AppSizedBox(width: 8),
          Container(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: 4.w,
              vertical: 2.h,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: AppColors.outlineVariant.withValues(alpha: 0.55),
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
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsetsDirectional.symmetric(horizontal: 4.w),
                  child: Text(
                    quantityText,
                    style: AppTextStyles.semiBold12.copyWith(
                      color: AppColors.onSurface,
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
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const AppSizedBox(width: 8),
          Material(
            color: AppColors.surfaceContainerLow,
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
                    size: 18.sp,
                    color: AppColors.outline,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
