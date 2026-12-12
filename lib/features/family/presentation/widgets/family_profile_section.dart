import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_buttom.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/features/family/presentation/widgets/family_app_settings_card.dart';
import 'package:tadbirrah/features/family/presentation/widgets/family_basics_card.dart';
import 'package:tadbirrah/features/family/presentation/widgets/family_food_preferences_card.dart';

class FamilyProfileSection extends StatelessWidget {
  const FamilyProfileSection({
    super.key,
    required this.householdName,
    required this.familySize,
    required this.dailyBudget,
    required this.allCategories,
    required this.selectedCategories,
    required this.dislikedSummary,
    required this.notificationsEnabled,
    required this.reminderTime,
    required this.isArabic,
    required this.isLightTheme,
    required this.onHouseholdNameChanged,
    required this.onFamilySizeChanged,
    required this.onBudgetChanged,
    required this.onToggleCategory,
    required this.onEditDislikedTap,
    required this.onNotificationsChanged,
    required this.onReminderTimeTap,
    required this.onLanguageChanged,
    required this.onThemeChanged,
    required this.onLogoutTap,
    required this.onDeleteAccountTap,
  });

  final String householdName;
  final int familySize;
  final int dailyBudget;
  final List<String> allCategories;
  final Set<String> selectedCategories;
  final String dislikedSummary;
  final bool notificationsEnabled;
  final String reminderTime;
  final bool isArabic;
  final bool isLightTheme;
  final ValueChanged<String> onHouseholdNameChanged;
  final ValueChanged<int> onFamilySizeChanged;
  final ValueChanged<int> onBudgetChanged;
  final ValueChanged<String> onToggleCategory;
  final VoidCallback onEditDislikedTap;
  final ValueChanged<bool> onNotificationsChanged;
  final VoidCallback onReminderTimeTap;
  final ValueChanged<bool> onLanguageChanged;
  final ValueChanged<bool> onThemeChanged;
  final VoidCallback onLogoutTap;
  final VoidCallback onDeleteAccountTap;

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FamilyBasicsCard(
          householdName: householdName,
          familySize: familySize,
          dailyBudget: dailyBudget,
          onHouseholdNameChanged: onHouseholdNameChanged,
          onFamilySizeChanged: onFamilySizeChanged,
          onBudgetChanged: onBudgetChanged,
        ),
        const AppSizedBox(height: 14),
        FamilyFoodPreferencesCard(
          allCategories: allCategories,
          selectedCategories: selectedCategories,
          dislikedSummary: dislikedSummary,
          onToggleCategory: onToggleCategory,
          onEditDislikedTap: onEditDislikedTap,
        ),
        const AppSizedBox(height: 14),
        FamilyAppSettingsCard(
          notificationsEnabled: notificationsEnabled,
          reminderTime: reminderTime,
          isArabic: isArabic,
          isLightTheme: isLightTheme,
          onNotificationsChanged: onNotificationsChanged,
          onReminderTimeTap: onReminderTimeTap,
          onLanguageChanged: onLanguageChanged,
          onThemeChanged: onThemeChanged,
        ),
        const AppSizedBox(height: 16),
        AppButton(
          text: LocaleKeys.familyLogout.tr(),
          height: 48.h,
          fontSize: 14.sp,
          backgroundColor: context.cardBg,
          textColor: context.isDarkMode
              ? AppColors.errorContainer
              : AppColors.error,
          borderColor: (context.isDarkMode
                  ? AppColors.errorContainer
                  : AppColors.error)
              .withValues(alpha: 0.3),
          onPressed: onLogoutTap,
        ),
        const AppSizedBox(height: 6),
        Center(
          child: TextButton(
            onPressed: onDeleteAccountTap,
            style: TextButton.styleFrom(
              foregroundColor: context.isDarkMode
                  ? AppColors.errorContainer.withValues(alpha: 0.85)
                  : AppColors.error.withValues(alpha: 0.85),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            ),
            child: Text(
              LocaleKeys.familyDeleteAccount.tr(),
              style: AppTextStyles.semiBold12.copyWith(
                color: context.isDarkMode
                    ? AppColors.errorContainer.withValues(alpha: 0.85)
                    : AppColors.error.withValues(alpha: 0.85),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
