import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_buttom.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class KitchenEmptyState extends StatelessWidget {
  const KitchenEmptyState({
    super.key,
    required this.onAddTap,
    this.isSearchResult = false,
  });

  final VoidCallback onAddTap;
  final bool isSearchResult;

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;

    return Padding(
      padding: EdgeInsetsDirectional.only(
        top: isSearchResult ? 28.h : 44.h,
        start: 12.w,
        end: 12.w,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Warm Layered Clay Illustration (Matching FavoritesEmptyState)
          SizedBox(
            width: 210.w,
            height: 180.h,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Outer soft clay ring
                Container(
                  width: 172.w,
                  height: 172.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.softSurface,
                    border: Border.all(color: context.cardBorder),
                  ),
                ),
                // Inner warm clay circle
                Container(
                  width: 124.w,
                  height: 124.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.highSurface,
                  ),
                ),
                // Tilted mini pantry card
                Transform.rotate(
                  angle: -0.05,
                  child: Container(
                    width: 132.w,
                    padding: EdgeInsets.all(10.r),
                    decoration: BoxDecoration(
                      color: context.cardBg,
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border.all(color: context.cardBorder),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.roastedEspresso
                              .withValues(alpha: 0.08),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _MiniPantryRow(
                          icon: HugeIcons.strokeRoundedCarrot,
                          iconColor: AppColors.primary,
                          iconBg: AppColors.primaryFixed.withValues(alpha: 0.6),
                          barWidth: 54.w,
                        ),
                        const AppSizedBox(height: 8),
                        _MiniPantryRow(
                          icon: HugeIcons.strokeRoundedBread01,
                          iconColor: AppColors.tertiary,
                          iconBg:
                              AppColors.tertiaryFixed.withValues(alpha: 0.75),
                          barWidth: 42.w,
                        ),
                        const AppSizedBox(height: 8),
                        _MiniPantryRow(
                          icon: HugeIcons.strokeRoundedSprout,
                          iconColor: AppColors.secondary,
                          iconBg:
                              AppColors.secondaryFixed.withValues(alpha: 0.75),
                          barWidth: 48.w,
                        ),
                      ],
                    ),
                  ),
                ),
                // Floating top-end badge
                PositionedDirectional(
                  top: 14.h,
                  end: 22.w,
                  child: Container(
                    width: 44.w,
                    height: 44.w,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.tertiaryFixed,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.16),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: HugeIcon(
                        icon: isSearchResult
                            ? HugeIcons.strokeRoundedSearch01
                            : HugeIcons.strokeRoundedShoppingBasket01,
                        size: 20.sp,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const AppSizedBox(height: 24),

          Text(
            isSearchResult
                ? LocaleKeys.familyNoMatchingIngredients.tr()
                : LocaleKeys.kitchenEmptyTitle.tr(),
            textAlign: TextAlign.center,
            style: AppTextStyles.semiBold20.copyWith(
              color: context.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const AppSizedBox(height: 8),
          Text(
            isSearchResult
                ? LocaleKeys.kitchenEmptyMessage.tr()
                : LocaleKeys.kitchenEmptySubtitle.tr(),
            textAlign: TextAlign.center,
            style: AppTextStyles.regular14.copyWith(
              color: context.textSecondary,
              height: 1.5,
            ),
          ),
          const AppSizedBox(height: 28),

          SizedBox(
            width: 240.w,
            child: AppButton(
              text: isSearchResult
                  ? LocaleKeys.kitchenAddIngredient.tr()
                  : LocaleKeys.kitchenEmptyCta.tr(),
              height: 50.h,
              icon: HugeIcons.strokeRoundedAddCircle,
              onPressed: onAddTap,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniPantryRow extends StatelessWidget {
  const _MiniPantryRow({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.barWidth,
  });

  final List<List<dynamic>> icon;
  final Color iconColor;
  final Color iconBg;
  final double barWidth;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 24.w,
          height: 24.w,
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Center(
            child: HugeIcon(
              icon: icon,
              size: 13.sp,
              color: iconColor,
            ),
          ),
        ),
        const AppSizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 7.h,
              width: barWidth,
              decoration: BoxDecoration(
                color: context.containerSurface,
                borderRadius: BorderRadius.circular(100.r),
              ),
            ),
            const AppSizedBox(height: 4),
            Container(
              height: 5.h,
              width: barWidth * 0.65,
              decoration: BoxDecoration(
                color: context.softSurface,
                borderRadius: BorderRadius.circular(100.r),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
