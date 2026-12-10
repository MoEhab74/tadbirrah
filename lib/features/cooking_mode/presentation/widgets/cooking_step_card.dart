import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class CookingStepCard extends StatelessWidget {
  final int stepNumber;
  final int stepMinutes;
  final String stepText;

  const CookingStepCard({
    super.key,
    required this.stepNumber,
    required this.stepMinutes,
    required this.stepText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.all(20.w),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: context.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: 12.w,
                  vertical: 5.h,
                ),
                decoration: BoxDecoration(
                  color: context.softSurface,
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: Text(
                  LocaleKeys.cookingModeStepPill.tr(
                    namedArgs: {'current': '$stepNumber'},
                  ),
                  style: AppTextStyles.semiBold12.copyWith(
                    color: context.accentPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                LocaleKeys.cookingModeStepMinutes.tr(
                  namedArgs: {'minutes': '$stepMinutes'},
                ),
                style: AppTextStyles.semiBold12.copyWith(
                  color: context.textSecondary,
                ),
              ),
            ],
          ),
          const AppSizedBox(height: 18),

          // Large, kitchen-friendly typography for easy reading while cooking
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: Align(
              key: ValueKey(stepNumber),
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                stepText,
                style: AppTextStyles.regular18.copyWith(
                  color: context.textPrimary,
                  fontWeight: FontWeight.w600,
                  height: 1.75,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
