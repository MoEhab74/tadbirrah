import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_buttom.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/core/widgets/app_text_field_widget.dart';

class FamilyBasicsCard extends StatelessWidget {
  const FamilyBasicsCard({
    super.key,
    required this.householdName,
    required this.familySize,
    required this.dailyBudget,
    required this.onHouseholdNameChanged,
    required this.onFamilySizeChanged,
    required this.onBudgetChanged,
  });

  final String householdName;
  final int familySize;
  final int dailyBudget;
  final ValueChanged<String> onHouseholdNameChanged;
  final ValueChanged<int> onFamilySizeChanged;
  final ValueChanged<int> onBudgetChanged;

  static const List<int> _budgetPresets = [100, 150, 200, 300];

  Future<void> _showEditNameSheet(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final controller = TextEditingController(text: householdName);

    final newName = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final bottomInset = MediaQuery.of(sheetContext).viewInsets.bottom;
        return Container(
          padding: EdgeInsetsDirectional.fromSTEB(
            20.w,
            14.h,
            20.w,
            bottomInset + 24.h,
          ),
          decoration: BoxDecoration(
            color: sheetContext.cardBg,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: sheetContext.cardBorder,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const AppSizedBox(height: 16),
                Text(
                  LocaleKeys.familyEditNameTitle.tr(),
                  style: AppTextStyles.semiBold16.copyWith(
                    color: sheetContext.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const AppSizedBox(height: 14),
                AppTextFormField(
                  controller: controller,
                  hintText: LocaleKeys.familyEditNameHint.tr(),
                  prefixIcon: Icon(
                    Icons.home_rounded,
                    color: sheetContext.accentPrimary,
                    size: 20.sp,
                  ),
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.isEmpty) {
                      return LocaleKeys.familyEditNameEmptyError.tr();
                    }
                    return null;
                  },
                ),
                const AppSizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        text: LocaleKeys.familyCancel.tr(),
                        height: 46.h,
                        fontSize: 13.sp,
                        backgroundColor: sheetContext.softSurface,
                        textColor: sheetContext.textSecondary,
                        borderColor: sheetContext.cardBorder,
                        onPressed: () => Navigator.of(sheetContext).pop(),
                      ),
                    ),
                    const AppSizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: AppButton(
                        text: LocaleKeys.familySaveChanges.tr(),
                        height: 46.h,
                        fontSize: 13.sp,
                        onPressed: () {
                          if (!formKey.currentState!.validate()) return;
                          Navigator.of(sheetContext).pop(controller.text.trim());
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    controller.dispose();
    if (newName != null && newName.isNotEmpty && newName != householdName) {
      onHouseholdNameChanged(newName);
    }
  }

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    return Container(
      padding: EdgeInsetsDirectional.all(16.r),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: context.cardBorder,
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
                  color: context.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                LocaleKeys.familyQuickEdit.tr(),
                style: AppTextStyles.semiBold12.copyWith(
                  color: context.accentPrimary,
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
                      LocaleKeys.familyHouseholdName.tr(),
                      style: AppTextStyles.regular12.copyWith(
                        fontSize: 11.sp,
                        color: context.textSecondary,
                      ),
                    ),
                    const AppSizedBox(height: 2),
                    Text(
                      householdName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.semiBold14.copyWith(
                        color: context.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const AppSizedBox(width: 10),
              InkWell(
                onTap: () => _showEditNameSheet(context),
                borderRadius: BorderRadius.circular(10.r),
                child: Container(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: 10.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: context.softSurface,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(
                      color: context.cardBorder,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.edit_rounded,
                        size: 14.sp,
                        color: context.accentPrimary,
                      ),
                      const AppSizedBox(width: 4),
                      Text(
                        LocaleKeys.familyEdit.tr(),
                        style: AppTextStyles.semiBold12.copyWith(
                          color: context.accentPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const AppSizedBox(height: 14),
          Divider(
            color: context.subtleDivider,
            height: 1,
          ),
          const AppSizedBox(height: 14),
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
                        color: context.textPrimary,
                      ),
                    ),
                    const AppSizedBox(height: 2),
                    Text(
                      LocaleKeys.familySizeHint.tr(),
                      style: AppTextStyles.regular12.copyWith(
                        fontSize: 11.sp,
                        color: context.textSecondary,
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
                  color: context.softSurface,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: context.cardBorder,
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
                          color: context.textPrimary,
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
            color: context.subtleDivider,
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
                  color: context.textPrimary,
                ),
              ),
              Text(
                LocaleKeys.familyEgpAmount.tr(
                  namedArgs: {'amount': '$dailyBudget'},
                ),
                style: AppTextStyles.semiBold14.copyWith(
                  color: context.accentPrimary,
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
                            : context.softSurface,
                        borderRadius: BorderRadius.circular(12.r),
                        border: isSelected
                            ? null
                            : Border.all(
                                color: context.cardBorder,
                              ),
                      ),
                      child: Text(
                        '$preset',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.semiBold12.copyWith(
                          color: isSelected
                              ? AppColors.onPrimary
                              : context.textSecondary,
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
          color: isPrimary ? AppColors.primary : context.cardBg,
          borderRadius: BorderRadius.circular(8.r),
          border: isPrimary
              ? null
              : Border.all(
                  color: context.cardBorder,
                ),
        ),
        child: Center(
          child: Text(
            label,
            style: AppTextStyles.semiBold14.copyWith(
              color: isPrimary ? AppColors.onPrimary : context.textPrimary,
              fontWeight: FontWeight.w700,
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }
}
