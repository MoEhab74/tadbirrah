import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class HomeBudgetCard extends StatelessWidget {
  const HomeBudgetCard({
    super.key,
    required this.dailyBudget,
    required this.familySize,
    this.onEditBudgetTap,
  });

  final int dailyBudget;
  final int familySize;
  final VoidCallback? onEditBudgetTap;

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    return Container(
      padding: EdgeInsetsDirectional.symmetric(horizontal: 14.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: context.cardBorder,
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            // Daily Budget Side
            Expanded(
              flex: 6,
              child: Row(
                children: [
                  Container(
                    width: 38.w,
                    height: 38.w,
                    decoration: BoxDecoration(
                      color: context.highSurface,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Center(
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedCash01,
                        size: 20.sp,
                        color: context.accentPrimary,
                      ),
                    ),
                  ),
                  const AppSizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          LocaleKeys.homeDailyLunchBudget.tr(),
                          style: AppTextStyles.regular12.copyWith(
                            color: context.textSecondary,
                          ),
                        ),
                        const AppSizedBox(height: 2),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: '$dailyBudget ',
                                style: AppTextStyles.bold22.copyWith(
                                  color: context.accentPrimary,
                                ),
                              ),
                              TextSpan(
                                text: LocaleKeys.homeEgpCurrency.tr(),
                                style: AppTextStyles.semiBold12.copyWith(
                                  color: context.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            VerticalDivider(
              width: 18.w,
              thickness: 1,
              color: context.subtleDivider,
            ),

            // Family Size & Quick Edit Side
            Expanded(
              flex: 5,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      HugeIcon(
                        icon: HugeIcons.strokeRoundedUserGroup,
                        size: 16.sp,
                        color: context.accentSecondary,
                      ),
                      const AppSizedBox(width: 6),
                      Text(
                        LocaleKeys.homeEnoughForMembers.tr(
                          namedArgs: {'count': '$familySize'},
                        ),
                        style: AppTextStyles.semiBold12.copyWith(
                          color: context.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const AppSizedBox(height: 8),
                  InkWell(
                    onTap: onEditBudgetTap,
                    borderRadius: BorderRadius.circular(100.r),
                    child: Container(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: 10.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: context.softSurface,
                        borderRadius: BorderRadius.circular(100.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          HugeIcon(
                            icon: HugeIcons.strokeRoundedEdit02,
                            size: 13.sp,
                            color: context.accentPrimary,
                          ),
                          const AppSizedBox(width: 5),
                          Text(
                            LocaleKeys.homeEditBudget.tr(),
                            style: AppTextStyles.semiBold12.copyWith(
                              fontSize: 11.sp,
                              color: context.accentPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
