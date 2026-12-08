import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class FamilyVotingCandidateCard extends StatelessWidget {
  const FamilyVotingCandidateCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.votes,
    required this.sharePercent,
    required this.isLeader,
    required this.isVotingDone,
    required this.onVoteTap,
  });

  final String title;
  final String subtitle;
  final int votes;
  final int sharePercent;
  final bool isLeader;
  final bool isVotingDone;
  final VoidCallback onVoteTap;

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: EdgeInsetsDirectional.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: isLeader
              ? AppColors.primary.withValues(alpha: 0.35)
              : AppColors.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.semiBold16.copyWith(
                              fontSize: 15.sp,
                              color: AppColors.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (isLeader) ...[
                          const AppSizedBox(width: 6),
                          Container(
                            padding: EdgeInsetsDirectional.symmetric(
                              horizontal: 8.w,
                              vertical: 2.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.tertiaryFixed
                                  .withValues(alpha: 0.72),
                              borderRadius: BorderRadius.circular(100.r),
                            ),
                            child: Text(
                              LocaleKeys.familyLeaderBadge.tr(),
                              style: AppTextStyles.semiBold12.copyWith(
                                fontSize: 10.sp,
                                color: AppColors.onTertiaryFixedVariant,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const AppSizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.regular12.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const AppSizedBox(width: 10),
              InkWell(
                onTap: isVotingDone ? null : onVoteTap,
                borderRadius: BorderRadius.circular(12.r),
                child: Container(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: 14.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: isVotingDone
                        ? AppColors.surface
                        : AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    isVotingDone
                        ? LocaleKeys.familyVotesCount.tr(
                            namedArgs: {'count': '$votes'},
                          )
                        : LocaleKeys.familyVoteButton.tr(),
                    style: AppTextStyles.semiBold12.copyWith(
                      color: isVotingDone
                          ? AppColors.outline
                          : AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const AppSizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(100.r),
                  child: LinearProgressIndicator(
                    value: (sharePercent / 100).clamp(0.0, 1.0),
                    minHeight: 5.h,
                    backgroundColor: AppColors.surfaceContainer,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isLeader ? AppColors.primary : AppColors.outlineVariant,
                    ),
                  ),
                ),
              ),
              const AppSizedBox(width: 10),
              SizedBox(
                width: 34.w,
                child: Text(
                  '$sharePercent٪',
                  textAlign: TextAlign.end,
                  style: AppTextStyles.semiBold12.copyWith(
                    fontSize: 11.sp,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
