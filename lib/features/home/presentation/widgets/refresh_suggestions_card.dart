import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class RefreshSuggestionsCard extends StatefulWidget {
  const RefreshSuggestionsCard({
    super.key,
    this.onTap,
  });

  final VoidCallback? onTap;

  @override
  State<RefreshSuggestionsCard> createState() => _RefreshSuggestionsCardState();
}

class _RefreshSuggestionsCardState extends State<RefreshSuggestionsCard> {
  double _turns = 0;

  void _handleTap() {
    setState(() => _turns += 0.5);
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    return Material(
      color: context.cardBg,
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        onTap: _handleTap,
        borderRadius: BorderRadius.circular(20.r),
        splashColor: AppColors.primary.withValues(alpha: 0.10),
        highlightColor: AppColors.primary.withValues(alpha: 0.05),
        child: Container(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: 14.w,
            vertical: 12.h,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: context.accentPrimary.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      LocaleKeys.homeDontLikeSuggestions.tr(),
                      style: AppTextStyles.semiBold14.copyWith(
                        color: context.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const AppSizedBox(height: 2),
                    Text(
                      LocaleKeys.homeGetAlternatives.tr(),
                      style: AppTextStyles.regular12.copyWith(
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const AppSizedBox(width: 10),
              Container(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: 14.w,
                  vertical: 9.h,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedRotation(
                      turns: _turns,
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedShuffle,
                        size: 16.sp,
                        color: AppColors.onPrimary,
                      ),
                    ),
                    const AppSizedBox(width: 6),
                    Text(
                      LocaleKeys.homeShuffleCta.tr(),
                      style: AppTextStyles.semiBold12.copyWith(
                        color: AppColors.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
