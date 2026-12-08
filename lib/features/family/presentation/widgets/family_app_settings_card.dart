import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class FamilyAppSettingsCard extends StatelessWidget {
  const FamilyAppSettingsCard({
    super.key,
    required this.notificationsEnabled,
    required this.isArabic,
    required this.isLightTheme,
    required this.onNotificationsChanged,
    required this.onLanguageChanged,
    required this.onThemeChanged,
  });

  final bool notificationsEnabled;
  final bool isArabic;
  final bool isLightTheme;
  final ValueChanged<bool> onNotificationsChanged;
  final ValueChanged<bool> onLanguageChanged;
  final ValueChanged<bool> onThemeChanged;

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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      LocaleKeys.familyDailyReminder.tr(),
                      style: AppTextStyles.semiBold14.copyWith(
                        fontSize: 13.sp,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const AppSizedBox(height: 2),
                    Text(
                      LocaleKeys.familyDailyReminderTime.tr(),
                      style: AppTextStyles.regular12.copyWith(
                        fontSize: 11.sp,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: notificationsEnabled,
                onChanged: onNotificationsChanged,
                activeTrackColor: AppColors.tertiary,
                activeThumbColor: AppColors.surfaceContainerLowest,
              ),
            ],
          ),
          const AppSizedBox(height: 10),
          Divider(
            color: AppColors.outlineVariant.withValues(alpha: 0.3),
            height: 1,
          ),
          const AppSizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                LocaleKeys.familyLanguage.tr(),
                style: AppTextStyles.semiBold14.copyWith(
                  fontSize: 13.sp,
                  color: AppColors.onSurface,
                ),
              ),
              _MiniSegmentedPills(
                firstLabel: 'العربية',
                secondLabel: 'EN',
                isFirstSelected: isArabic,
                onChanged: onLanguageChanged,
              ),
            ],
          ),
          const AppSizedBox(height: 12),
          Divider(
            color: AppColors.outlineVariant.withValues(alpha: 0.3),
            height: 1,
          ),
          const AppSizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                LocaleKeys.familyTheme.tr(),
                style: AppTextStyles.semiBold14.copyWith(
                  fontSize: 13.sp,
                  color: AppColors.onSurface,
                ),
              ),
              _MiniSegmentedPills(
                firstLabel: LocaleKeys.familyThemeLight.tr(),
                secondLabel: LocaleKeys.familyThemeDark.tr(),
                isFirstSelected: isLightTheme,
                onChanged: onThemeChanged,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniSegmentedPills extends StatelessWidget {
  const _MiniSegmentedPills({
    required this.firstLabel,
    required this.secondLabel,
    required this.isFirstSelected,
    required this.onChanged,
  });

  final String firstLabel;
  final String secondLabel;
  final bool isFirstSelected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    return Container(
      padding: EdgeInsets.all(3.r),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _MiniPillItem(
            label: firstLabel,
            isSelected: isFirstSelected,
            onTap: () => onChanged(true),
          ),
          const AppSizedBox(width: 4),
          _MiniPillItem(
            label: secondLabel,
            isSelected: !isFirstSelected,
            onTap: () => onChanged(false),
          ),
        ],
      ),
    );
  }
}

class _MiniPillItem extends StatelessWidget {
  const _MiniPillItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9.r),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: 12.w,
          vertical: 5.h,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.surfaceContainerLowest
              : Colors.transparent,
          borderRadius: BorderRadius.circular(9.r),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.onSurface.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: AppTextStyles.semiBold12.copyWith(
            color:
                isSelected ? AppColors.primary : AppColors.onSurfaceVariant,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
