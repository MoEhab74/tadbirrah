import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/widgets/app_buttom.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

/// Reusable premium offline / no-connection state matching Tadbirrah's
/// Egyptian Clay & Terracotta design system.
class AppOfflineWidget extends StatelessWidget {
  const AppOfflineWidget({
    super.key,
    required this.onRetry,
    this.title,
    this.subtitle,
    this.retryLabel,
    this.secondaryActionLabel,
    this.onSecondaryAction,
  });

  final VoidCallback onRetry;
  final String? title;
  final String? subtitle;
  final String? retryLabel;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(horizontal: 12.w, vertical: 32.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Warm layered clay rings + floating offline emblem
          SizedBox(
            width: 176.w,
            height: 176.w,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Outer soft clay halo
                Container(
                  width: 168.w,
                  height: 168.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surfaceContainerLow,
                    border: Border.all(
                      color: AppColors.outlineVariant.withValues(alpha: 0.4),
                    ),
                  ),
                ),
                // Middle terracotta wash
                Container(
                  width: 122.w,
                  height: 122.w,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surfaceContainerHigh,
                  ),
                ),
                // Inner elevated emblem
                Container(
                  width: 78.w,
                  height: 78.w,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.16),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color:
                            AppColors.roastedEspresso.withValues(alpha: 0.08),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(
                      Icons.wifi_off_rounded,
                      size: 34.sp,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                // Small floating status dot badge
                PositionedDirectional(
                  top: 32.h,
                  end: 34.w,
                  child: Container(
                    width: 26.w,
                    height: 26.w,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primaryFixed,
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Container(
                        width: 10.w,
                        height: 10.w,
                        decoration: const BoxDecoration(
                          color: AppColors.error,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const AppSizedBox(height: 22),

          Text(
            title ?? LocaleKeys.commonOfflineTitle.tr(),
            textAlign: TextAlign.center,
            style: AppTextStyles.semiBold20.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const AppSizedBox(height: 8),
          Padding(
            padding: EdgeInsetsDirectional.symmetric(horizontal: 12.w),
            child: Text(
              subtitle ?? LocaleKeys.commonOfflineDefaultSubtitle.tr(),
              textAlign: TextAlign.center,
              style: AppTextStyles.regular14.copyWith(
                color: AppColors.onSurfaceVariant,
                height: 1.55,
              ),
            ),
          ),
          const AppSizedBox(height: 26),

          // Primary Retry CTA
          SizedBox(
            width: 220.w,
            child: AppButton(
              text: retryLabel ?? LocaleKeys.commonRetry.tr(),
              height: 50.h,
              icon: HugeIcons.strokeRoundedRefresh,
              onPressed: onRetry,
            ),
          ),

          // Optional Secondary Offline Shortcut (e.g., Open Kitchen)
          if (secondaryActionLabel != null && onSecondaryAction != null) ...[
            const AppSizedBox(height: 12),
            Material(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14.r),
              child: InkWell(
                onTap: onSecondaryAction,
                borderRadius: BorderRadius.circular(14.r),
                child: Container(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: 18.w,
                    vertical: 11.h,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.22),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      HugeIcon(
                        icon: HugeIcons.strokeRoundedRefrigerator,
                        size: 16.sp,
                        color: AppColors.primary,
                      ),
                      const AppSizedBox(width: 8),
                      Text(
                        secondaryActionLabel!,
                        style: AppTextStyles.semiBold12.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
