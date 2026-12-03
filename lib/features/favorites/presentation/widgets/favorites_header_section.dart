import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/core/widgets/family_top_bar.dart';

class FavoritesHeaderSection extends StatelessWidget {
  const FavoritesHeaderSection({
    super.key,
    required this.familyName,
    required this.totalCount,
  });

  final String familyName;
  final int totalCount;

  String get _countLabel {
    if (totalCount == 1) return 'وصفة واحدة محفوظة';
    if (totalCount == 2) return 'وصفتان محفوظتان';
    if (totalCount >= 3 && totalCount <= 10) return '$totalCount وصفات محفوظة';
    return '$totalCount وصفة محفوظة';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FamilyTopBar(familyName: familyName),
        const AppSizedBox(height: 14),
        Divider(
          color: AppColors.outlineVariant.withValues(alpha: 0.35),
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
                  'وجباتك المفضلة',
                  style: AppTextStyles.semiBold24.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
                const AppSizedBox(height: 2),
                Text(
                  'أكلات بيتك اللي بتحبوها دايماً',
                  style: AppTextStyles.regular12.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            if (totalCount > 0)
              Container(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: 10.w,
                  vertical: 5.h,
                ),
                decoration: BoxDecoration(
                  color: AppColors.tertiaryFixed.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: Text(
                  _countLabel,
                  style: AppTextStyles.semiBold12.copyWith(
                    color: AppColors.onTertiaryFixedVariant,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
