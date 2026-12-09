import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';

class AppSegmentedToggleIndicator extends StatelessWidget {
  const AppSegmentedToggleIndicator({
    super.key,
    required this.isFirstSelected,
    this.borderRadius,
    this.color,
    this.duration = const Duration(milliseconds: 250),
  });

  final bool isFirstSelected;
  final double? borderRadius;
  final Color? color;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return AnimatedAlign(
      duration: duration,
      curve: Curves.easeInOut,
      alignment: isFirstSelected
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.centerEnd,
      child: FractionallySizedBox(
        widthFactor: 0.5,
        heightFactor: 1.0,
        child: Container(
          decoration: BoxDecoration(
            color: color ?? context.cardBg,
            borderRadius: BorderRadius.circular((borderRadius ?? 12).r),
            boxShadow: [
              BoxShadow(
                color: AppColors.onSurface.withValues(alpha: 0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
