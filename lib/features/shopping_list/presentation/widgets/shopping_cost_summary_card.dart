import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class ShoppingCostSummaryCard extends StatelessWidget {
  final int remainingCostEgp;
  final int checkedCount;
  final int totalCount;

  const ShoppingCostSummaryCard({
    super.key,
    required this.remainingCostEgp,
    required this.checkedCount,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.all(16.w),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: context.cardBorder),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                LocaleKeys.shoppingRemainingTotalTitle.tr(),
                style: AppTextStyles.regular12.copyWith(
                  color: context.textSecondary,
                ),
              ),
              const AppSizedBox(height: 4),
              Text(
                LocaleKeys.recipeEgpAmount.tr(
                  namedArgs: {'amount': '$remainingCostEgp'},
                ),
                style: AppTextStyles.bold22.copyWith(
                  color: context.accentPrimary,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                LocaleKeys.shoppingCheckedSummary.tr(
                  namedArgs: {
                    'checked': '$checkedCount',
                    'total': '$totalCount',
                  },
                ),
                style: AppTextStyles.semiBold12.copyWith(
                  color: context.oliveBadgeText,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const AppSizedBox(height: 4),
              Text(
                LocaleKeys.shoppingTapHint.tr(),
                style: AppTextStyles.regular12.copyWith(
                  fontSize: 11.sp,
                  color: context.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
