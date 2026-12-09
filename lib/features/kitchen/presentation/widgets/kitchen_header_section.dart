import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/core/widgets/family_top_bar.dart';

class KitchenHeaderSection extends StatelessWidget {
  const KitchenHeaderSection({
    super.key,
    required this.familyName,
    required this.totalItemsCount,
    this.onAddTap,
  });

  final String familyName;
  final int totalItemsCount;
  final VoidCallback? onAddTap;

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FamilyTopBar(familyName: familyName),
        const AppSizedBox(height: 14),
        Divider(
          color: context.subtleDivider,
          height: 1,
        ),
        const AppSizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  LocaleKeys.kitchenTitle.tr(),
                  style: AppTextStyles.semiBold24.copyWith(
                    color: context.textPrimary,
                  ),
                ),
                const AppSizedBox(height: 2),
                Text(
                  LocaleKeys.kitchenItemsInHome.tr(
                    namedArgs: {'count': '$totalItemsCount'},
                  ),
                  style: AppTextStyles.regular12.copyWith(
                    color: context.textSecondary,
                  ),
                ),
              ],
            ),
            Material(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(100.r),
              child: InkWell(
                onTap: onAddTap,
                borderRadius: BorderRadius.circular(100.r),
                child: Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: 14.w,
                    vertical: 9.h,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      HugeIcon(
                        icon: HugeIcons.strokeRoundedAdd01,
                        size: 16.sp,
                        color: AppColors.onPrimary,
                      ),
                      const AppSizedBox(width: 6),
                      Text(
                        LocaleKeys.kitchenAddIngredient.tr(),
                        style: AppTextStyles.semiBold12.copyWith(
                          color: AppColors.onPrimary,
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
      ],
    );
  }
}
