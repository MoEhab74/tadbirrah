import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/shared/widgets/app_segmented_toggle.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/core/widgets/family_top_bar.dart';

class FamilyHeaderSection extends StatelessWidget {
  const FamilyHeaderSection({
    super.key,
    required this.familyName,
    required this.isVotingTab,
    required this.votedCount,
    required this.totalVoters,
    required this.onTabChanged,
    this.onNotificationsTap,
  });

  final String familyName;
  final bool isVotingTab;
  final int votedCount;
  final int totalVoters;
  final ValueChanged<bool> onTabChanged;
  final VoidCallback? onNotificationsTap;

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    final clampedVoted = votedCount.clamp(0, totalVoters);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FamilyTopBar(
          familyName: familyName,
          onNotificationsTap: onNotificationsTap,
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
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    LocaleKeys.familyTitle.tr(),
                    style: AppTextStyles.semiBold24.copyWith(
                      color: AppColors.onSurface,
                    ),
                  ),
                  const AppSizedBox(height: 2),
                  Text(
                    isVotingTab
                        ? LocaleKeys.familyVotingSubtitle.tr()
                        : LocaleKeys.familyProfileSubtitle.tr(),
                    style: AppTextStyles.regular12.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (isVotingTab) ...[
              const AppSizedBox(width: 8),
              Container(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: 10.w,
                  vertical: 5.h,
                ),
                decoration: BoxDecoration(
                  color: AppColors.tertiaryFixed.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: Text(
                  LocaleKeys.familyVotedProgress.tr(
                    namedArgs: {
                      'voted': '$clampedVoted',
                      'total': '$totalVoters',
                    },
                  ),
                  style: AppTextStyles.semiBold12.copyWith(
                    color: AppColors.onTertiaryFixedVariant,
                  ),
                ),
              ),
            ],
          ],
        ),
        const AppSizedBox(height: 16),
        AppSegmentedToggle(
          firstLabel: LocaleKeys.familyTabProfile.tr(),
          secondLabel: LocaleKeys.familyTabVoting.tr(),
          isFirstSelected: !isVotingTab,
          onFirstTap: () => onTabChanged(false),
          onSecondTap: () => onTabChanged(true),
        ),
      ],
    );
  }
}
