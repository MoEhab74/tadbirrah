import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class KitchenHeaderSection extends StatelessWidget {
  const KitchenHeaderSection({
    super.key,
    required this.familyName,
    required this.totalItemsCount,
  });

  final String familyName;
  final int totalItemsCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 42.w,
              height: 42.w,
              padding: EdgeInsets.all(6.r),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
              child: Image.asset('assets/images/app_logo_light.png'),
            ),
            const AppSizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'أهلاً يا أهل البيت',
                    style: AppTextStyles.semiBold12.copyWith(
                      color: AppColors.secondary,
                    ),
                  ),
                  Text(
                    familyName,
                    style: AppTextStyles.semiBold16.copyWith(
                      color: AppColors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLowest,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              child: Center(
                child: HugeIcon(
                  icon: HugeIcons.strokeRoundedNotification02,
                  size: 20.sp,
                  color: AppColors.onSurface,
                ),
              ),
            ),
          ],
        ),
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
                  'مطبخي',
                  style: AppTextStyles.semiBold24.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
                const AppSizedBox(height: 2),
                Text(
                  'كل مكونات البيت في مكان واحد',
                  style: AppTextStyles.regular12.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            Container(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: 12.w,
                vertical: 6.h,
              ),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(100.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6.w,
                    height: 6.w,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const AppSizedBox(width: 6),
                  Text(
                    '$totalItemsCount صنف متوفر في البيت',
                    style: AppTextStyles.semiBold12.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
