import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class FamilyFoodPreferencesCard extends StatelessWidget {
  const FamilyFoodPreferencesCard({
    super.key,
    required this.allCategories,
    required this.selectedCategories,
    required this.dislikedSummary,
    required this.onToggleCategory,
    required this.onEditDislikedTap,
  });

  final List<String> allCategories;
  final Set<String> selectedCategories;
  final String dislikedSummary;
  final ValueChanged<String> onToggleCategory;
  final VoidCallback onEditDislikedTap;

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
          Text(
            LocaleKeys.familyFoodPrefsTitle.tr(),
            style: AppTextStyles.semiBold14.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const AppSizedBox(height: 2),
          Text(
            LocaleKeys.familyFoodPrefsHint.tr(),
            style: AppTextStyles.regular12.copyWith(
              fontSize: 11.sp,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const AppSizedBox(height: 12),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: allCategories.map((category) {
              final isSelected = selectedCategories.contains(category);
              return InkWell(
                onTap: () => onToggleCategory(category),
                borderRadius: BorderRadius.circular(100.r),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: 14.w,
                    vertical: 7.h,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withValues(alpha: 0.12)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(100.r),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.30)
                          : AppColors.outlineVariant.withValues(alpha: 0.50),
                    ),
                  ),
                  child: Text(
                    LocaleKeys.translateCategory(category),
                    style: AppTextStyles.semiBold12.copyWith(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.onSurfaceVariant,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const AppSizedBox(height: 14),
          Divider(
            color: AppColors.outlineVariant.withValues(alpha: 0.3),
            height: 1,
          ),
          const AppSizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      LocaleKeys.familyDislikedTitle.tr(),
                      style: AppTextStyles.semiBold14.copyWith(
                        fontSize: 13.sp,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const AppSizedBox(height: 2),
                    Text(
                      dislikedSummary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.regular12.copyWith(
                        fontSize: 11.sp,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const AppSizedBox(width: 10),
              InkWell(
                onTap: onEditDislikedTap,
                borderRadius: BorderRadius.circular(100.r),
                child: Container(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                  child: Text(
                    LocaleKeys.familyEdit.tr(),
                    style: AppTextStyles.semiBold12.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
