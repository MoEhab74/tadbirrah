import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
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
    final _ = context.locale;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _QuickActionCard(
              icon: HugeIcons.strokeRoundedCookingPot,
              iconBgColor: AppColors.surfaceContainerHigh,
              iconColor: AppColors.primary,
              title: LocaleKeys.homeAllRecipes.tr(),
              subtitle: LocaleKeys.homeEgyptianRecipesCount.tr(
                namedArgs: {'count': '$totalRecipesCount'},
              ),
              onTap: onAllRecipesTap,
            ),
          ),
          const AppSizedBox(width: 12),
          Expanded(
            child: _QuickActionCard(
              icon: HugeIcons.strokeRoundedUserGroup,
              iconBgColor: AppColors.tertiaryFixed.withValues(alpha: 0.7),
              iconColor: AppColors.tertiary,
              title: LocaleKeys.homeFamilyVoting.tr(),
              subtitle: LocaleKeys.homeFamilyVotingSubtitle.tr(),
              onTap: onFamilyVotingTap,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final List<List<dynamic>> icon;
  final Color iconBgColor;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20.r),
      child: Container(
        padding: EdgeInsetsDirectional.all(14.r),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: AppColors.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 42.w,
                  height: 42.w,
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Center(
                    child: HugeIcon(
                      icon: icon,
                      size: 21.sp,
                      color: iconColor,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14.sp,
                  color: AppColors.outline,
                ),
              ],
            ),
            const AppSizedBox(height: 12),
            Text(
              title,
              style: AppTextStyles.semiBold16.copyWith(
                color: AppColors.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            const AppSizedBox(height: 4),
            Text(
              subtitle,
              style: AppTextStyles.regular12.copyWith(
                color: AppColors.onSurfaceVariant,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
