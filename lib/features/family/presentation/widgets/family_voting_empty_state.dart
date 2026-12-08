import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/widgets/app_buttom.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class FamilyVotingEmptyState extends StatelessWidget {
  const FamilyVotingEmptyState({
    super.key,
    required this.onRefreshTap,
  });

  final VoidCallback onRefreshTap;

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    return Padding(
      padding: EdgeInsetsDirectional.only(top: 32.h, start: 12.w, end: 12.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 210.w,
            height: 180.h,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 172.w,
                  height: 172.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surfaceContainerLow,
                    border: Border.all(
                      color: AppColors.outlineVariant.withValues(alpha: 0.35),
                    ),
                  ),
                ),
                Container(
                  width: 124.w,
                  height: 124.w,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surfaceContainerHigh,
                  ),
                ),
                Transform.rotate(
                  angle: -0.05,
                  child: Container(
                    width: 132.w,
                    padding: EdgeInsetsDirectional.all(12.r),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border.all(
                        color: AppColors.outlineVariant.withValues(alpha: 0.5),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.roastedEspresso
                              .withValues(alpha: 0.08),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _MiniVoteRow(
                          barFactor: 0.85,
                          barColor: AppColors.primary,
                        ),
                        AppSizedBox(height: 10),
                        _MiniVoteRow(
                          barFactor: 0.55,
                          barColor: AppColors.tertiary,
                        ),
                        AppSizedBox(height: 10),
                        _MiniVoteRow(
                          barFactor: 0.30,
                          barColor: AppColors.outlineVariant,
                        ),
                      ],
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: 14.h,
                  end: 22.w,
                  child: Container(
                    width: 44.w,
                    height: 44.w,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primaryFixed,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.14),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedUserGroup03,
                        size: 20.sp,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const AppSizedBox(height: 24),
          Text(
            LocaleKeys.familyEmptyVotingTitle.tr(),
            textAlign: TextAlign.center,
            style: AppTextStyles.semiBold20.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const AppSizedBox(height: 8),
          Text(
            LocaleKeys.familyEmptyVotingSubtitle.tr(),
            textAlign: TextAlign.center,
            style: AppTextStyles.regular14.copyWith(
              color: AppColors.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const AppSizedBox(height: 28),
          SizedBox(
            width: 240.w,
            child: AppButton(
              text: LocaleKeys.familyRefreshSuggestions.tr(),
              height: 50.h,
              icon: HugeIcons.strokeRoundedRefresh,
              onPressed: onRefreshTap,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniVoteRow extends StatelessWidget {
  const _MiniVoteRow({
    required this.barFactor,
    required this.barColor,
  });

  final double barFactor;
  final Color barColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 6.h,
          width: 64.w,
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(100.r),
          ),
        ),
        const AppSizedBox(height: 5),
        Container(
          height: 6.h,
          decoration: BoxDecoration(
            color: AppColors.surfaceContainer,
            borderRadius: BorderRadius.circular(100.r),
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FractionallySizedBox(
              widthFactor: barFactor,
              child: Container(
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: BorderRadius.circular(100.r),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
