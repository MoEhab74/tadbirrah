import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/shared/widgets/app_segmented_toggle_indicator.dart';
import 'package:tadbirrah/core/shared/widgets/app_segmented_toggle_item.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';

class AppSegmentedToggle extends StatelessWidget {
  const AppSegmentedToggle({
    super.key,
    required this.firstLabel,
    required this.secondLabel,
    required this.isFirstSelected,
    this.onFirstTap,
    this.onSecondTap,
    this.height = 52,
    this.borderRadius = 16,
    this.indicatorRadius = 12,
    this.backgroundColor,
    this.indicatorColor,
    this.borderColor,
  });

  final String firstLabel;
  final String secondLabel;
  final bool isFirstSelected;
  final VoidCallback? onFirstTap;
  final VoidCallback? onSecondTap;
  final double height;
  final double borderRadius;
  final double indicatorRadius;
  final Color? backgroundColor;
  final Color? indicatorColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height.h,
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: backgroundColor ?? context.containerSurface,
        borderRadius: BorderRadius.circular(borderRadius.r),
        border: borderColor != null ? Border.all(color: borderColor!) : null,
      ),
      child: Stack(
        children: [
          AppSegmentedToggleIndicator(
            isFirstSelected: isFirstSelected,
            borderRadius: indicatorRadius,
            color: indicatorColor,
          ),
          Row(
            children: [
              Expanded(
                child: AppSegmentedToggleItem(
                  label: firstLabel,
                  isSelected: isFirstSelected,
                  onTap: onFirstTap,
                ),
              ),
              Expanded(
                child: AppSegmentedToggleItem(
                  label: secondLabel,
                  isSelected: !isFirstSelected,
                  onTap: onSecondTap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
