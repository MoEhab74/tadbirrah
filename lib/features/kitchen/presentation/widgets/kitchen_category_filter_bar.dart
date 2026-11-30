import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class KitchenCategoryFilterBar extends StatefulWidget {
  const KitchenCategoryFilterBar({super.key});

  @override
  State<KitchenCategoryFilterBar> createState() =>
      _KitchenCategoryFilterBarState();
}

class _KitchenCategoryFilterBarState extends State<KitchenCategoryFilterBar> {
  static const List<MapEntry<String, int>> _categories = [
    MapEntry('الكل', 14),
    MapEntry('خضار', 5),
    MapEntry('لحوم ودواجن', 2),
    MapEntry('أساسيات وبقوليات', 4),
    MapEntry('ألبان وبيض', 3),
  ];

  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const AppSizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = _categories[index];
          final isSelected = index == _selectedIndex;

          return GestureDetector(
            onTap: () => setState(() => _selectedIndex = index),
            child: Container(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: 14.w,
                vertical: 6.h,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(100.r),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.key,
                    style: AppTextStyles.semiBold12.copyWith(
                      color: isSelected
                          ? AppColors.onPrimary
                          : AppColors.onSurfaceVariant,
                    ),
                  ),
                  const AppSizedBox(width: 6),
                  Text(
                    '${item.value}',
                    style: AppTextStyles.semiBold12.copyWith(
                      color: isSelected
                          ? AppColors.onPrimary
                          : AppColors.onSurfaceVariant,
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
