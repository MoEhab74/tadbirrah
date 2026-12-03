import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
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
    return Material(
      color: AppColors.surfaceContainerLow,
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
              color: AppColors.primary.withValues(alpha: 0.22),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'مش عاجبك الاقتراحات؟',
                      style: AppTextStyles.semiBold14.copyWith(
                        color: AppColors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const AppSizedBox(height: 2),
                    Text(
                      'هاتي بدائل تانية على قد ميزانيتك',
                      style: AppTextStyles.regular12.copyWith(
                        color: AppColors.onSurfaceVariant,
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
                      'غيّريهم',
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
