import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import '../theme/styles/app_colors.dart';
import '../theme/styles/app_shadows.dart';
import '../theme/styles/app_text_styles.dart';

class CustomBottomNavBar extends StatelessWidget {
  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const List<({List<List<dynamic>> icon, String labelKey})> _items = [
    (icon: HugeIcons.strokeRoundedHome01, labelKey: LocaleKeys.navHome),
    (icon: HugeIcons.strokeRoundedRefrigerator, labelKey: LocaleKeys.navKitchen),
    (icon: HugeIcons.strokeRoundedFavourite, labelKey: LocaleKeys.navFavorites),
    (icon: HugeIcons.strokeRoundedUserGroup03, labelKey: LocaleKeys.navFamily),
  ];

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(20.w, 0, 20.w, 6.h),
        // The first layer of the Glassmorphism effect: a container with a shadow and rounded corners
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30.r),
            boxShadow: AppShadows.floating,
          ),
          // The second layer of the Glassmorphism effect: a ClipRRect to detect the rounded corners for the BackdropFilter
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30.r),
            // The third layer of the Glassmorphism effect: a BackdropFilter to apply the blur effect
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
              // The fourth layer of the Glassmorphism effect: a container with a gradient and border to create the glass-like appearance
              child: Container(
                height: 68.h,
                padding: EdgeInsets.symmetric(horizontal: 8.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: isDark
                        ? [
                            AppColors.surfaceDark.withValues(alpha: 0.72),
                            AppColors.surfaceDark.withValues(alpha: 0.52),
                          ]
                        : [
                            Colors.white.withValues(alpha: 0.72),
                            Colors.white.withValues(alpha: 0.42),
                          ],
                  ),
                  borderRadius: BorderRadius.circular(30.r),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.16)
                        : Colors.white.withValues(alpha: 0.8),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(_items.length, (index) {
                    final item = _items[index];
                    final isSelected = currentIndex == index;
                    final color = isSelected
                        ? (isDark
                            ? AppColors.inversePrimary
                            : AppColors.primary)
                        : AppColors.outline;

                    return Expanded(
                      child: GestureDetector(
                        onTap: () => onTap(index),
                        behavior: HitTestBehavior.opaque,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          margin: EdgeInsets.symmetric(
                            horizontal: 3.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24.r),
                            gradient: isSelected
                                ? LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: isDark
                                        ? [
                                            AppColors.inversePrimary
                                                .withValues(alpha: 0.20),
                                            AppColors.inversePrimary
                                                .withValues(alpha: 0.08),
                                          ]
                                        : [
                                            AppColors.primary
                                                .withValues(alpha: 0.14),
                                            AppColors.primary
                                                .withValues(alpha: 0.05),
                                          ],
                                  )
                                : null,
                            border: isSelected
                                ? Border.all(
                                    color: isDark
                                        ? AppColors.inversePrimary
                                            .withValues(alpha: 0.28)
                                        : AppColors.primary
                                            .withValues(alpha: 0.22),
                                    width: 1,
                                  )
                                : null,
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.08),
                                      blurRadius: 10,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              HugeIcon(
                                icon: item.icon,
                                size: 22.sp,
                                color: color,
                              ),
                              SizedBox(height: 3.h),
                              Text(
                                item.labelKey.tr(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.semiBold12.copyWith(
                                  fontSize: 10.sp,
                                  color: color,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
