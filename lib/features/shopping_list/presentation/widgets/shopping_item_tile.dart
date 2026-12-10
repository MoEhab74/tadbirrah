import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/features/shopping_list/data/models/shopping_item_model.dart';

class ShoppingItemTile extends StatelessWidget {
  final ShoppingItemModel item;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const ShoppingItemTile({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final checked = item.isChecked;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: checked ? 0.65 : 1.0,
        child: Container(
          padding: EdgeInsetsDirectional.fromSTEB(14.w, 12.h, 10.w, 12.h),
          decoration: BoxDecoration(
            color: checked ? context.softSurface : context.cardBg,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: context.cardBorder),
          ),
          child: Row(
            children: [
              // Checkbox circle/square
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 24.w,
                height: 24.w,
                decoration: BoxDecoration(
                  color: checked ? AppColors.tertiary : context.cardBg,
                  borderRadius: BorderRadius.circular(7.r),
                  border: Border.all(
                    color: checked ? AppColors.tertiary : context.cardBorder,
                    width: 1.5,
                  ),
                ),
                child: checked
                    ? Icon(
                        Icons.check_rounded,
                        size: 15.sp,
                        color: AppColors.onPrimary,
                      )
                    : null,
              ),
              const AppSizedBox(width: 12),

              // Item name + quantity & category
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.nameAr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.semiBold14.copyWith(
                        color: context.textPrimary,
                        fontWeight: FontWeight.w700,
                        decoration: checked
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    const AppSizedBox(height: 2),
                    Text(
                      '${item.formattedQuantity} • ${LocaleKeys.translateCategory(item.category)}',
                      style: AppTextStyles.regular12.copyWith(
                        fontSize: 11.sp,
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const AppSizedBox(width: 8),

              // Estimated cost
              Text(
                LocaleKeys.recipeEgpAmount.tr(
                  namedArgs: {'amount': '${item.estimatedCostEgp}'},
                ),
                style: AppTextStyles.semiBold12.copyWith(
                  color: context.accentPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const AppSizedBox(width: 4),

              // Remove button
              InkWell(
                onTap: onDelete,
                borderRadius: BorderRadius.circular(8.r),
                child: Padding(
                  padding: EdgeInsets.all(4.w),
                  child: Icon(
                    Icons.close_rounded,
                    size: 16.sp,
                    color: context.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
