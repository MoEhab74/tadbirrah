import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class FavoritesCategoryFilterBar extends StatelessWidget {
  const FavoritesCategoryFilterBar({
    super.key,
    required this.categoryCounts,
    required this.selectedCategory,
    required this.onSelected,
  });

  final Map<String, int> categoryCounts;
  final String selectedCategory;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    final entries = categoryCounts.entries.toList();

    return SizedBox(
      height: 38.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: entries.length,
        separatorBuilder: (_, __) => const AppSizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = entries[index];
          final isSelected = item.key == selectedCategory;

          return GestureDetector(
            onTap: () => onSelected(item.key),
            child: Container(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: 14.w,
                vertical: 6.h,
              ),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : context.cardBg,
                borderRadius: BorderRadius.circular(100.r),
                border: Border.all(
                  color: isSelected ? AppColors.primary : context.cardBorder,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    LocaleKeys.translateCategory(item.key),
                    style: AppTextStyles.semiBold12.copyWith(
                      color: isSelected
                          ? AppColors.onPrimary
                          : context.textSecondary,
                    ),
                  ),
                  const AppSizedBox(width: 6),
                  Text(
                    '(${item.value})',
                    style: AppTextStyles.semiBold12.copyWith(
                      color: isSelected
                          ? AppColors.onPrimary
                          : context.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
