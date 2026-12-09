import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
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
        color: context.cardBg,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: context.cardBorder,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: context.highSurface,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Center(
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedUserGroup03,
                size: 20.sp,
                color: context.accentPrimary,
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
                    color: context.textPrimary,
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
                    color: context.textSecondary,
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
                  backgroundColor: context.highSurface,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    context.isDarkMode
                        ? AppColors.tertiaryFixedDim
                        : AppColors.tertiary,
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$clampedVoted/$totalVoters',
                      style: AppTextStyles.semiBold12.copyWith(
                        color: context.isDarkMode
                            ? AppColors.tertiaryFixedDim
                            : AppColors.tertiary,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      LocaleKeys.familyVotedLabel.tr(),
                      style: AppTextStyles.regular12.copyWith(
                        fontSize: 10.sp,
                        color: context.textSecondary,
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
