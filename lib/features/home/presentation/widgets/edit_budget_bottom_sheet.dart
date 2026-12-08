import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class EditBudgetBottomSheet extends StatelessWidget {
  const EditBudgetBottomSheet({
    super.key,
    required this.currentBudget,
    required this.onBudgetSelected,
  });

  final int currentBudget;
  final ValueChanged<double> onBudgetSelected;

  static const List<int> _budgetOptions = [75, 100, 150, 200, 250, 300, 400];

  static Future<void> show(
    BuildContext context, {
    required int currentBudget,
    required ValueChanged<double> onBudgetSelected,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EditBudgetBottomSheet(
        currentBudget: currentBudget,
        onBudgetSelected: onBudgetSelected,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(20.w, 12.h, 20.w, 28.h),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 44.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.outlineVariant,
                borderRadius: BorderRadius.circular(100.r),
              ),
            ),
          ),
          const AppSizedBox(height: 16),
          Text(
            LocaleKeys.homeEditBudgetTitle.tr(),
            style: AppTextStyles.semiBold20.copyWith(
              color: AppColors.onSurface,
            ),
          ),
          const AppSizedBox(height: 4),
          Text(
            LocaleKeys.homeEditBudgetSubtitle.tr(),
            style: AppTextStyles.regular12.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const AppSizedBox(height: 16),
          Wrap(
            spacing: 10.w,
            runSpacing: 10.h,
            children: _budgetOptions.map((amount) {
              final isSelected = amount == currentBudget;
              return GestureDetector(
                onTap: () {
                  onBudgetSelected(amount.toDouble());
                  Navigator.of(context).pop();
                },
                child: Container(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: 16.w,
                    vertical: 10.h,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(100.r),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.outlineVariant.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Text(
                    LocaleKeys.familyEgpAmount.tr(
                      namedArgs: {'amount': '$amount'},
                    ),
                    style: AppTextStyles.semiBold14.copyWith(
                      color: isSelected
                          ? AppColors.onPrimary
                          : AppColors.onSurface,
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
