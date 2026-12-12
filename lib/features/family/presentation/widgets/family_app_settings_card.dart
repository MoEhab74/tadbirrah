import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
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
    required this.reminderTime,
    required this.onReminderTimeTap,
  });

  final bool notificationsEnabled;
  final bool isArabic;
  final bool isLightTheme;
  final ValueChanged<bool> onNotificationsChanged;
  final ValueChanged<bool> onLanguageChanged;
  final ValueChanged<bool> onThemeChanged;
  final String reminderTime;
  final VoidCallback onReminderTimeTap;

  TimeOfDay _parseReminderTime(String raw) {
    final parts = raw.split(':');
    final hour = parts.isNotEmpty ? (int.tryParse(parts[0]) ?? 11) : 11;
    final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    return TimeOfDay(hour: hour.clamp(0, 23), minute: minute.clamp(0, 59));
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      LocaleKeys.familyDailyReminder.tr(),
                      style: AppTextStyles.semiBold14.copyWith(
                        fontSize: 13.sp,
                        color: context.textPrimary,
                      ),
                    ),
                    const AppSizedBox(height: 2),
                    InkWell(
                      onTap: notificationsEnabled ? onReminderTimeTap : null,
                      borderRadius: BorderRadius.circular(8.r),
                      child: Padding(
                        padding: EdgeInsetsDirectional.symmetric(vertical: 2.h),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              size: 13.sp,
                              color: notificationsEnabled
                                  ? context.accentPrimary
                                  : context.textSecondary,
                            ),
                            const AppSizedBox(width: 4),
                            Flexible(
                              child: Text(
                                LocaleKeys.familyDailyReminderTime.tr(
                                  namedArgs: {
                                    'time': _parseReminderTime(reminderTime)
                                        .format(context),
                                  },
                                ),
                                style: AppTextStyles.regular12.copyWith(
                                  fontSize: 11.sp,
                                  color: notificationsEnabled
                                      ? context.accentPrimary
                                      : context.textSecondary,
                                  fontWeight: notificationsEnabled
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                              ),
                            ),
                          ],
                        ),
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
            color: context.subtleDivider,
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
                  color: context.textPrimary,
                ),
              ),
              _MiniSegmentedPills(
                firstLabel: 'العربية',
                secondLabel: 'EN',
                isFirstSelected: isArabic,
                keepFixedOrder: true,
                onChanged: onLanguageChanged,
              ),
            ],
          ),
          const AppSizedBox(height: 12),
          Divider(
            color: context.subtleDivider,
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
                  color: context.textPrimary,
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

class _MiniSegmentedPills extends StatefulWidget {
  const _MiniSegmentedPills({
    required this.firstLabel,
    required this.secondLabel,
    required this.isFirstSelected,
    required this.onChanged,
    this.keepFixedOrder = false,
  });

  final String firstLabel;
  final String secondLabel;
  final bool isFirstSelected;
  final ValueChanged<bool> onChanged;
  final bool keepFixedOrder;

  @override
  State<_MiniSegmentedPills> createState() => _MiniSegmentedPillsState();
}

class _MiniSegmentedPillsState extends State<_MiniSegmentedPills> {
  static const _animDuration = Duration(milliseconds: 240);

  late bool _selectedFirst;

  @override
  void initState() {
    super.initState();
    _selectedFirst = widget.isFirstSelected;
  }

  @override
  void didUpdateWidget(covariant _MiniSegmentedPills oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isFirstSelected != widget.isFirstSelected) {
      _selectedFirst = widget.isFirstSelected;
    }
  }

  void _handleTap(bool selectFirst) {
    if (_selectedFirst == selectFirst) return;
    setState(() => _selectedFirst = selectFirst);
    widget.onChanged(selectFirst);
  }

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;

    // Step 1: Fixed-size outer track so both halves are always equal width.
    final content = Container(
      width: 132.w,
      height: 34.h,
      padding: EdgeInsets.all(3.r),
      decoration: BoxDecoration(
        color: context.softSurface,
        borderRadius: BorderRadius.circular(12.r),
      ),
      // Step 2: Stack with 2 layers (sliding pill underneath + labels on top).
      child: Stack(
        children: [
          // Layer 1 (Bottom): Sliding active pill indicator.
          AnimatedAlign(
            duration: _animDuration,
            curve: Curves.easeOutCubic,
            alignment: _selectedFirst
                ? AlignmentDirectional.centerStart
                : AlignmentDirectional.centerEnd,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: context.cardBg,
                  borderRadius: BorderRadius.circular(9.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.onSurface.withValues(alpha: 0.06),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Layer 2 (Top): Two equal-width tappable labels.
          Row(
            children: [
              _MiniPillLabel(
                label: widget.firstLabel,
                isSelected: _selectedFirst,
                duration: _animDuration,
                onTap: () => _handleTap(true),
              ),
              _MiniPillLabel(
                label: widget.secondLabel,
                isSelected: !_selectedFirst,
                duration: _animDuration,
                onTap: () => _handleTap(false),
              ),
            ],
          ),
        ],
      ),
    );

    if (widget.keepFixedOrder) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: content,
      );
    }
    return content;
  }
}

class _MiniPillLabel extends StatelessWidget {
  const _MiniPillLabel({
    required this.label,
    required this.isSelected,
    required this.duration,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Step 3: Expanded gives each label exactly 50% width, matching the pill.
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          // Step 4: Smoothly animate text color & weight in sync with the pill.
          child: AnimatedDefaultTextStyle(
            duration: duration,
            curve: Curves.easeOutCubic,
            style: AppTextStyles.semiBold12.copyWith(
              color: isSelected ? context.accentPrimary : context.textSecondary,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}
