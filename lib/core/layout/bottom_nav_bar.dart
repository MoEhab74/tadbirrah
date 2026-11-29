import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import '../theme/styles/app_colors.dart';
import '../theme/styles/app_shadows.dart';

class CustomBottomNavBar extends StatelessWidget {
  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  // List of huge icons for the bottom navigation bar
  static const List<List<List<dynamic>>> _icons = [
    HugeIcons.strokeRoundedHome01,
    HugeIcons.strokeRoundedKitchenUtensils,
    HugeIcons.strokeRoundedFavourite,
    HugeIcons.strokeRoundedUserGroup,
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        child: Container(
          // 1. Shadow OUTSIDE ClipRRect
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30.r),
            boxShadow: AppShadows.floating,
          ),
          child: ClipRRect(
            // 2. Clip the blur to the pill shape
            borderRadius: BorderRadius.circular(30.r),
            child: BackdropFilter(
              // 3. Blur whatever scrolls behind the bar
              filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
              child: Container(
                height: 64.h,
                padding: EdgeInsets.symmetric(horizontal: 12.w),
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
                            Colors.white.withValues(alpha: 0.65),
                            Colors.white.withValues(alpha: 0.35),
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
                  children: List.generate(_icons.length, (index) {
                    final isSelected = currentIndex == index;

                    return IconButton(
                      onPressed: () => onTap(index),
                      padding: EdgeInsets.all(8.w),
                      constraints:
                          BoxConstraints(minWidth: 48.w, minHeight: 48.h),
                      icon: HugeIcon(
                        icon: _icons[index],
                        size: 24.sp,
                        color: isSelected
                            ? (isDark
                                ? AppColors.inversePrimary
                                : AppColors.primary)
                            : AppColors.outline,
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
