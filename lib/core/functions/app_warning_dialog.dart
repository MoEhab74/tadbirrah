import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

Future<bool?> showAppWarningDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmText = 'Confirm',
  String cancelText = 'Cancel',
  VoidCallback? onConfirm,
  bool isDestructive = false,
}) {
  return showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: AppColors.roastedEspresso.withValues(alpha: 0.52),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (ctx, _, __) {
      final accentColor = isDestructive
          ? (ctx.isDarkMode ? AppColors.errorContainer : AppColors.error)
          : ctx.accentPrimary;
      final haloColor = isDestructive
          ? AppColors.error.withValues(alpha: ctx.isDarkMode ? 0.16 : 0.10)
          : ctx.accentPrimary.withValues(alpha: 0.12);

      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: double.infinity,
              padding: EdgeInsetsDirectional.fromSTEB(22.w, 26.h, 22.w, 20.h),
              decoration: BoxDecoration(
                color: ctx.cardBg,
                borderRadius: BorderRadius.circular(26.r),
                border: Border.all(color: ctx.cardBorder),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.roastedEspresso.withValues(alpha: 0.22),
                    blurRadius: 32,
                    offset: const Offset(0, 16),
                    spreadRadius: -6,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Layered clay emblem matching Tadbirrah visual identity
                  Container(
                    width: 68.w,
                    height: 68.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: haloColor,
                    ),
                    child: Center(
                      child: Container(
                        width: 48.w,
                        height: 48.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: ctx.softSurface,
                          border: Border.all(
                            color: accentColor.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Center(
                          child: HugeIcon(
                            icon: isDestructive
                                ? HugeIcons.strokeRoundedLogout02
                                : HugeIcons.strokeRoundedAlert02,
                            size: 22.sp,
                            color: accentColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const AppSizedBox(height: 18),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.semiBold20.copyWith(
                      color: ctx.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const AppSizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.regular14.copyWith(
                      color: ctx.textSecondary,
                      height: 1.55,
                    ),
                  ),
                  const AppSizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 46.h,
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: ctx.softSurface,
                              foregroundColor: ctx.textPrimary,
                              side: BorderSide(color: ctx.cardBorder),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14.r),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              cancelText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.semiBold14.copyWith(
                                color: ctx.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const AppSizedBox(width: 10),
                      Expanded(
                        child: SizedBox(
                          height: 46.h,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(ctx).pop(true);
                              onConfirm?.call();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isDestructive
                                  ? AppColors.error
                                  : AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14.r),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              confirmText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.semiBold14.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (ctx, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}
