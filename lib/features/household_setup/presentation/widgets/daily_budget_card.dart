import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class DailyBudgetCard extends StatelessWidget {
  const DailyBudgetCard({
    super.key,
    required this.selectedBudget,
    required this.onBudgetSelected,
    this.presets = const [100, 150, 200, 250],
  });

  final int? selectedBudget;
  final ValueChanged<int> onBudgetSelected;
  final List<int> presets;

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(
          color: context.cardBorder,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            LocaleKeys.setupDailyBudgetTitle.tr(),
            style: AppTextStyles.semiBold14.copyWith(
              color: context.textPrimary,
            ),
          ),
          const AppSizedBox(height: 12),
          Text(
            selectedBudget != null
                ? LocaleKeys.setupBudgetEgpFull.tr(
                    namedArgs: {'amount': '$selectedBudget'},
                  )
                : LocaleKeys.setupPickBudgetPlaceholder.tr(),
            style: AppTextStyles.semiBold24.copyWith(
              color: selectedBudget != null
                  ? context.accentPrimary
                  : AppColors.outline,
            ),
          ),
          const AppSizedBox(height: 16),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: presets.map((amount) {
              final isSelected = selectedBudget == amount;
              return GestureDetector(
                onTap: () => onBudgetSelected(amount),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 10.h,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : context.softSurface,
                    borderRadius: BorderRadius.circular(24.r),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : context.cardBorder,
                      width: 1,
                    ),
                  ),
                  child: Text(
                    LocaleKeys.setupBudgetEgpShort.tr(
                      namedArgs: {'amount': '$amount'},
                    ),
                    style: AppTextStyles.semiBold12.copyWith(
                      color: isSelected
                          ? AppColors.onPrimary
                          : context.textSecondary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
