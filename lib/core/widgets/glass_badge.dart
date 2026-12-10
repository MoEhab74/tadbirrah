import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';

/// Sleek frosted smoked-glass pill for overlays on top of food photos.
class GlassBadge extends StatelessWidget {
  final Widget child;
  final Color? tintColor;
  final EdgeInsetsGeometry? padding;

  const GlassBadge({
    super.key,
    required this.child,
    this.tintColor,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(100.r),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: padding ??
              EdgeInsetsDirectional.symmetric(horizontal: 11.w, vertical: 5.h),
          decoration: BoxDecoration(
            color:
                tintColor ?? AppColors.roastedEspresso.withValues(alpha: 0.56),
            borderRadius: BorderRadius.circular(100.r),
            border: Border.all(
              color: AppColors.onPrimary.withValues(alpha: 0.22),
              width: 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Sleek frosted smoked-glass circular icon button for photo overlays.
class GlassCircleButton extends StatelessWidget {
  final VoidCallback? onTap;
  final Widget child;
  final double? size;

  const GlassCircleButton({
    super.key,
    required this.onTap,
    required this.child,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    final dim = size ?? 36.w;
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Material(
          color: AppColors.roastedEspresso.withValues(alpha: 0.54),
          shape: CircleBorder(
            side: BorderSide(
              color: AppColors.onPrimary.withValues(alpha: 0.22),
              width: 1,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: dim,
              height: dim,
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );
  }
}
