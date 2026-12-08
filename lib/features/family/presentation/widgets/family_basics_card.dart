import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class FamilyBasicsCard extends StatelessWidget {
  const FamilyBasicsCard({
    super.key,
    required this.familySize,
    required this.dailyBudget,
    required this.onFamilySizeChanged,
    required this.onBudgetChanged,
  });

  final int familySize;
  final int dailyBudget;
  final ValueChanged<int> onFamilySizeChanged;
  final ValueChanged<int> onBudgetChanged;

  static const List<int> _budgetPresets = [100, 150, 200, 300];

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    return Container(
      padding: EdgeInsetsDirectional.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                LocaleKeys.familyBasicsTitle.tr(),
                style: AppTextStyles.semiBold14.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                LocaleKeys.familyQuickEdit.tr(),
                style: AppTextStyles.semiBold12.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const AppSizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      LocaleKeys.familySize.tr(),
                      style: AppTextStyles.semiBold14.copyWith(
                        fontSize: 13.sp,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const AppSizedBox(height: 2),
                    Text(
                      LocaleKeys.familySizeHint.tr(),
                      style: AppTextStyles.regular12.copyWith(
                        fontSize: 11.sp,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: 6.w,
                  vertical: 4.h,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: AppColors.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _StepperButton(
                      label: '+',
                      isPrimary: true,
                      onTap: () =>
                          onFamilySizeChanged((familySize + 1).clamp(1, 12)),
                    ),
                    SizedBox(
                      width: 72.w,
                      child: Text(
                        LocaleKeys.familyMembersCount.tr(
                          namedArgs: {'count': '$familySize'},
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.semiBold14.copyWith(
                          fontSize: 13.sp,
                          color: AppColors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    _StepperButton(
                      label: '−',
                      isPrimary: false,
                      onTap: () =>
                          onFamilySizeChanged((familySize - 1).clamp(1, 12)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const AppSizedBox(height: 14),
          Divider(
            color: AppColors.outlineVariant.withValues(alpha: 0.3),
            height: 1,
          ),
          const AppSizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                LocaleKeys.familyDailyBudget.tr(),
                style: AppTextStyles.semiBold14.copyWith(
                  fontSize: 13.sp,
                  color: AppColors.onSurface,
                ),
              ),
              Text(
                LocaleKeys.familyEgpAmount.tr(
                  namedArgs: {'amount': '$dailyBudget'},
                ),
                style: AppTextStyles.semiBold14.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const AppSizedBox(height: 10),
          Row(
            children: List.generate(_budgetPresets.length, (index) {
              final preset = _budgetPresets[index];
              final isSelected = preset == dailyBudget;
              return Expanded(
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    end: index == _budgetPresets.length - 1 ? 0 : 6.w,
                  ),
                  child: InkWell(
                    onTap: () => onBudgetChanged(preset),
                    borderRadius: BorderRadius.circular(12.r),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: EdgeInsets.symmetric(vertical: 7.h),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(12.r),
                        border: isSelected
                            ? null
                            : Border.all(
                                color: AppColors.outlineVariant
                                    .withValues(alpha: 0.5),
                              ),
                      ),
                      child: Text(
                        '$preset',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.semiBold12.copyWith(
                          color: isSelected
                              ? AppColors.onPrimary
                              : AppColors.onSurfaceVariant,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.label,
    required this.isPrimary,
    required this.onTap,
  });

  final String label;
  final bool isPrimary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        width: 28.w,
        height: 28.w,
        decoration: BoxDecoration(
          color: isPrimary
              ? AppColors.primary
              : AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(8.r),
          border: isPrimary
              ? null
              : Border.all(
                  color: AppColors.outlineVariant.withValues(alpha: 0.6),
                ),
        ),
        child: Center(
          child: Text(
            label,
            style: AppTextStyles.semiBold14.copyWith(
              color: isPrimary ? AppColors.onPrimary : AppColors.onSurface,
              fontWeight: FontWeight.w700,
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }
}
