import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class DislikedIngredientsSection extends StatelessWidget {
  const DislikedIngredientsSection({
    super.key,
    required this.ingredients,
    required this.selectedIds,
    required this.onIngredientToggled,
    required this.onAddMoreTap,
  });

  /// Map of ingredient id -> Arabic name
  final Map<String, String> ingredients;
  final Set<String> selectedIds;
  final ValueChanged<String> onIngredientToggled;
  final VoidCallback onAddMoreTap;

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          LocaleKeys.setupDislikedSectionTitle.tr(),
          style: AppTextStyles.semiBold14.copyWith(
            color: context.textPrimary,
          ),
        ),
        const AppSizedBox(height: 12),
        Wrap(
          spacing: 8.w,
          runSpacing: 10.h,
          children: [
            ...ingredients.entries.map((entry) {
              final isSelected = selectedIds.contains(entry.key);
              final errColor = context.isDarkMode
                  ? AppColors.errorContainer
                  : AppColors.error;
              return GestureDetector(
                onTap: () => onIngredientToggled(entry.key),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 10.h,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? (context.isDarkMode
                            ? AppColors.error.withValues(alpha: 0.28)
                            : AppColors.errorContainer.withValues(alpha: 0.6))
                        : context.cardBg,
                    borderRadius: BorderRadius.circular(24.r),
                    border: Border.all(
                      color: isSelected
                          ? errColor.withValues(alpha: 0.6)
                          : context.cardBorder,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.close,
                        size: 14.sp,
                        color: isSelected ? errColor : context.textSecondary,
                      ),
                      const AppSizedBox(width: 6),
                      Text(
                        entry.value,
                        style: AppTextStyles.semiBold12.copyWith(
                          color: isSelected ? errColor : context.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            GestureDetector(
              onTap: onAddMoreTap,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 14.w,
                  vertical: 10.h,
                ),
                decoration: BoxDecoration(
                  color: context.cardBg,
                  borderRadius: BorderRadius.circular(24.r),
                  border: Border.all(
                    color: context.cardBorder,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.add,
                      size: 15.sp,
                      color: context.textSecondary,
                    ),
                    const AppSizedBox(width: 4),
                    Text(
                      LocaleKeys.kitchenAddIngredient.tr(),
                      style: AppTextStyles.semiBold12.copyWith(
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
