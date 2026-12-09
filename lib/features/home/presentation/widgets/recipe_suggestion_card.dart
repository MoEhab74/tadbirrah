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

class RecipeSuggestionCard extends StatelessWidget {
  const RecipeSuggestionCard({
    super.key,
    required this.title,
    required this.matchPercent,
    required this.totalMinutes,
    required this.availableCount,
    required this.totalIngredientsCount,
    required this.missingCostEgp,
    this.imageUrl,
    this.isFavorite = false,
    this.onFavoriteTap,
    this.onViewRecipeTap,
  });

  final String title;
  final int matchPercent;
  final int totalMinutes;
  final int availableCount;
  final int totalIngredientsCount;
  final int missingCostEgp;
  final String? imageUrl;
  final bool isFavorite;
  final VoidCallback? onFavoriteTap;
  final VoidCallback? onViewRecipeTap;

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    final isReadyFromPantry = missingCostEgp <= 0;

    return GestureDetector(
      onTap: onViewRecipeTap,
      child: Container(
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(
            color: context.cardBorder,
          ),
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Recipe Image + Overlay Badges
            SizedBox(
              height: 150.h,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  imageUrl != null && imageUrl!.isNotEmpty
                      ? Image.network(
                          imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Image.asset(
                            'assets/images/meal.png',
                            fit: BoxFit.cover,
                          ),
                        )
                      : Image.asset(
                          'assets/images/meal.png',
                          fit: BoxFit.cover,
                        ),

                  // Match Percentage Badge (Top Start)
                  PositionedDirectional(
                    top: 10.h,
                    start: 10.w,
                    child: Container(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: 10.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(100.r),
                      ),
                      child: Text(
                        LocaleKeys.homeMatchFromKitchen.tr(
                          namedArgs: {'percent': '$matchPercent'},
                        ),
                        style: AppTextStyles.semiBold12.copyWith(
                          color: AppColors.tertiary,
                        ),
                      ),
                    ),
                  ),

                  // Time Badge + Favorite Button (Top End)
                  PositionedDirectional(
                    top: 10.h,
                    end: 10.w,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: EdgeInsetsDirectional.symmetric(
                            horizontal: 10.w,
                            vertical: 5.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(100.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              HugeIcon(
                                icon: HugeIcons.strokeRoundedStopWatch,
                                size: 13.sp,
                                color: AppColors.onSurface,
                              ),
                              const AppSizedBox(width: 4),
                              Text(
                                LocaleKeys.homeMinutesShort.tr(
                                  namedArgs: {'minutes': '$totalMinutes'},
                                ),
                                style: AppTextStyles.semiBold12.copyWith(
                                  color: AppColors.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const AppSizedBox(width: 6),
                        InkWell(
                          onTap: onFavoriteTap,
                          borderRadius: BorderRadius.circular(100.r),
                          child: Container(
                            width: 34.w,
                            height: 34.w,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.92),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: isFavorite
                                  ? Icon(
                                      Icons.favorite_rounded,
                                      size: 18.sp,
                                      color: AppColors.error,
                                    )
                                  : HugeIcon(
                                      icon: HugeIcons.strokeRoundedFavourite,
                                      size: 18.sp,
                                      color: AppColors.onSurface,
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Details & Primary CTA
            Padding(
              padding: EdgeInsetsDirectional.all(14.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.semiBold16.copyWith(
                      color: context.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const AppSizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        LocaleKeys.homeAvailableIngredientsRatio.tr(
                          namedArgs: {
                            'available': '$availableCount',
                            'total': '$totalIngredientsCount',
                          },
                        ),
                        style: AppTextStyles.regular12.copyWith(
                          color: context.textSecondary,
                        ),
                      ),
                      Text(
                        '  •  ',
                        style: AppTextStyles.regular12.copyWith(
                          color: AppColors.outline,
                        ),
                      ),
                      Flexible(
                        child: Text(
                          isReadyFromPantry
                              ? LocaleKeys.homeReadyFromPantry.tr()
                              : LocaleKeys.homeMissingCostApprox.tr(
                                  namedArgs: {'cost': '$missingCostEgp'},
                                ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.semiBold12.copyWith(
                            color: isReadyFromPantry
                                ? (context.isDarkMode
                                    ? AppColors.tertiaryFixedDim
                                    : AppColors.tertiary)
                                : context.accentPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const AppSizedBox(height: 12),
                  AppButton(
                    text: LocaleKeys.homeViewRecipeCta.tr(),
                    height: 52.h,
                    icon: HugeIcons.strokeRoundedChefHat,
                    onPressed: onViewRecipeTap,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
