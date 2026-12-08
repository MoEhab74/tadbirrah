import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class FamilyVotingStatusCard extends StatelessWidget {
  const FamilyVotingStatusCard({
    super.key,
    required this.votedCount,
    required this.totalVoters,
    this.leaderName,
  });

  final int votedCount;
  final int totalVoters;
  final String? leaderName;

  bool get _isComplete => totalVoters > 0 && votedCount >= totalVoters;

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    final clampedVoted = votedCount.clamp(0, totalVoters);
    final progress = totalVoters > 0 ? (clampedVoted / totalVoters) : 0.0;

    return Container(
      padding: EdgeInsetsDirectional.symmetric(horizontal: 14.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Center(
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedUserGroup03,
                size: 20.sp,
                color: AppColors.primary,
              ),
            ),
          ),
          const AppSizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isComplete
                      ? LocaleKeys.familyVotingComplete.tr()
                      : LocaleKeys.familyVotingTurn.tr(
                          namedArgs: {'turn': '${clampedVoted + 1}'},
                        ),
                  style: AppTextStyles.semiBold14.copyWith(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const AppSizedBox(height: 3),
                Text(
                  _isComplete && leaderName != null
                      ? LocaleKeys.familyVotingWinnerPrefix.tr(
                          namedArgs: {'meal': leaderName!},
                        )
                      : LocaleKeys.familyVotingPassPhone.tr(),
                  style: AppTextStyles.regular12.copyWith(
                    color: AppColors.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const AppSizedBox(width: 12),
          SizedBox(
            width: 56.w,
            height: 56.w,
            child: Stack(
              fit: StackFit.expand,
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  strokeWidth: 4.5.w,
                  strokeCap: StrokeCap.round,
                  backgroundColor: AppColors.surfaceContainerHigh,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.tertiary,
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$clampedVoted/$totalVoters',
                      style: AppTextStyles.semiBold12.copyWith(
                        color: AppColors.tertiary,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      LocaleKeys.familyVotedLabel.tr(),
                      style: AppTextStyles.regular12.copyWith(
                        fontSize: 10.sp,
                        color: AppColors.onSurfaceVariant,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
