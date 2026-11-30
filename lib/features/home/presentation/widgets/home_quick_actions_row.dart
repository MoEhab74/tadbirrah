import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class HomeQuickActionsRow extends StatelessWidget {
  const HomeQuickActionsRow({
    super.key,
    required this.totalRecipesCount,
    this.onAllRecipesTap,
    this.onFamilyVotingTap,
  });

  final int totalRecipesCount;
  final VoidCallback? onAllRecipesTap;
  final VoidCallback? onFamilyVotingTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickActionCard(
            icon: HugeIcons.strokeRoundedCookingPot,
            title: 'كل الوصفات',
            subtitle: '$totalRecipesCount وصفة مصرية',
            onTap: onAllRecipesTap,
          ),
        ),
        const AppSizedBox(width: 12),
        Expanded(
          child: _QuickActionCard(
            icon: HugeIcons.strokeRoundedUserGroup,
            title: 'التصويت العائلي',
            subtitle: 'خلّي العيلة تختار سوا',
            onTap: onFamilyVotingTap,
          ),
        ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final List<List<dynamic>> icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18.r),
      child: Container(
        padding: EdgeInsetsDirectional.all(14.r),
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
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Center(
                child: HugeIcon(
                  icon: icon,
                  size: 19.sp,
                  color: AppColors.primary,
                ),
              ),
            ),
            const AppSizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.semiBold14.copyWith(
                      color: AppColors.onSurface,
                    ),
                  ),
                  const AppSizedBox(height: 2),
                  Text(
                    subtitle,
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
          ],
        ),
      ),
    );
  }
}
