import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class HomeKitchenPreviewCard extends StatelessWidget {
  const HomeKitchenPreviewCard({
    super.key,
    required this.totalPantryItems,
    required this.previewItems,
    required this.onOpenKitchenTap,
  });

  final int totalPantryItems;
  final List<String> previewItems;
  final VoidCallback onOpenKitchenTap;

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              HugeIcon(
                icon: HugeIcons.strokeRoundedKitchenUtensils,
                size: 20.sp,
                color: AppColors.primary,
              ),
              const AppSizedBox(width: 8),
              Expanded(
                child: Text(
                  LocaleKeys.homeKitchenPreviewTitle.tr(),
                  style: AppTextStyles.semiBold16.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: 10.w,
                  vertical: 4.h,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: Text(
                  LocaleKeys.homeAvailableItemsCount.tr(
                    namedArgs: {'count': '$totalPantryItems'},
                  ),
                  style: AppTextStyles.semiBold12.copyWith(
                    color: AppColors.secondary,
                  ),
                ),
              ),
            ],
          ),
          const AppSizedBox(height: 12),
          if (previewItems.isEmpty)
            Text(
              LocaleKeys.homeKitchenEmptyHint.tr(),
              style: AppTextStyles.regular12.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            )
          else
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: previewItems.map((label) {
                return Container(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                  child: Text(
                    label,
                    style: AppTextStyles.semiBold12.copyWith(
                      color: AppColors.onSurface,
                    ),
                  ),
                );
              }).toList(),
            ),
          const AppSizedBox(height: 14),
          Material(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(14.r),
            child: InkWell(
              onTap: onOpenKitchenTap,
              borderRadius: BorderRadius.circular(14.r),
              splashColor: AppColors.primary.withValues(alpha: 0.10),
              child: Container(
                height: 48.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.28),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    HugeIcon(
                      icon: HugeIcons.strokeRoundedKitchenUtensils,
                      size: 18.sp,
                      color: AppColors.primary,
                    ),
                    const AppSizedBox(width: 8),
                    Text(
                      LocaleKeys.homeOpenKitchenCta.tr(),
                      style: AppTextStyles.semiBold14.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
