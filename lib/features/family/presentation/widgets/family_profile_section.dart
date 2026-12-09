import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/features/family/presentation/widgets/family_app_settings_card.dart';
import 'package:tadbirrah/features/family/presentation/widgets/family_basics_card.dart';
import 'package:tadbirrah/features/family/presentation/widgets/family_food_preferences_card.dart';

class FamilyProfileSection extends StatelessWidget {
  const FamilyProfileSection({
    super.key,
    required this.familySize,
    required this.dailyBudget,
    required this.allCategories,
    required this.selectedCategories,
    required this.dislikedSummary,
    required this.notificationsEnabled,
    required this.isArabic,
    required this.isLightTheme,
    required this.onFamilySizeChanged,
    required this.onBudgetChanged,
    required this.onToggleCategory,
    required this.onEditDislikedTap,
    required this.onNotificationsChanged,
    required this.onLanguageChanged,
    required this.onThemeChanged,
    required this.onLogoutTap,
    required this.onDeleteAccountTap,
  });

  final int familySize;
  final int dailyBudget;
  final List<String> allCategories;
  final Set<String> selectedCategories;
  final String dislikedSummary;
  final bool notificationsEnabled;
  final bool isArabic;
  final bool isLightTheme;
  final ValueChanged<int> onFamilySizeChanged;
  final ValueChanged<int> onBudgetChanged;
  final ValueChanged<String> onToggleCategory;
  final VoidCallback onEditDislikedTap;
  final ValueChanged<bool> onNotificationsChanged;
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
          familySize: familySize,
          dailyBudget: dailyBudget,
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
          isArabic: isArabic,
          isLightTheme: isLightTheme,
          onNotificationsChanged: onNotificationsChanged,
          onLanguageChanged: onLanguageChanged,
          onThemeChanged: onThemeChanged,
        ),
        const AppSizedBox(height: 16),
        SizedBox(
          height: 48.h,
          child: OutlinedButton(
            onPressed: onLogoutTap,
            style: OutlinedButton.styleFrom(
              backgroundColor: context.cardBg,
              foregroundColor: context.isDarkMode
                  ? AppColors.errorContainer
                  : AppColors.error,
              side: BorderSide(
                color: (context.isDarkMode
                        ? AppColors.errorContainer
                        : AppColors.error)
                    .withValues(alpha: 0.3),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
            ),
            child: Text(
              LocaleKeys.familyLogout.tr(),
              style: AppTextStyles.semiBold14.copyWith(
                color: context.isDarkMode
                    ? AppColors.errorContainer
                    : AppColors.error,
              ),
            ),
          ),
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
