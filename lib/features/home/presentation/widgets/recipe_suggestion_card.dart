import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_buttom.dart';
import 'package:tadbirrah/core/widgets/app_recipe_image.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/core/widgets/glass_badge.dart';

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
    this.rescuedIngredientNames = const [],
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
  final List<String> rescuedIngredientNames;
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
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isBounded = constraints.hasBoundedHeight;
            final details = Padding(
              padding: EdgeInsetsDirectional.all(14.r),
              child: Column(
                mainAxisSize: isBounded ? MainAxisSize.max : MainAxisSize.min,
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
                  if (rescuedIngredientNames.isNotEmpty) ...[
                    const AppSizedBox(height: 8),
                    Container(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: 10.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: context.oliveBadgeBg,
                        borderRadius: BorderRadius.circular(100.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.eco_rounded,
                            size: 13.sp,
                            color: context.oliveBadgeText,
                          ),
                          const AppSizedBox(width: 5),
                          Flexible(
                            child: Text(
                              LocaleKeys.homeRescueBadge.tr(
                                namedArgs: {
                                  'items':
                                      rescuedIngredientNames.take(2).join('، '),
                                },
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.semiBold12.copyWith(
                                fontSize: 11.sp,
                                color: context.oliveBadgeText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (isBounded) const Spacer(),
                  const AppSizedBox(height: 12),
                  AppButton(
                    text: LocaleKeys.homeViewRecipeCta.tr(),
                    height: 52.h,
                    icon: HugeIcons.strokeRoundedChefHat,
                    onPressed: onViewRecipeTap,
                  ),
                ],
              ),
            );

            return Column(
              mainAxisSize: isBounded ? MainAxisSize.max : MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Recipe Image + Overlay Badges
                SizedBox(
                  height: 150.h,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildRecipeImage(),

                      // Match Percentage Badge (Top Start)
                      PositionedDirectional(
                        top: 10.h,
                        start: 10.w,
                        child: GlassBadge(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 7.w,
                                height: 7.w,
                                decoration: const BoxDecoration(
                                  color: AppColors.tertiaryFixed,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const AppSizedBox(width: 6),
                              Text(
                                LocaleKeys.homeMatchFromKitchen.tr(
                                  namedArgs: {'percent': '$matchPercent'},
                                ),
                                style: AppTextStyles.semiBold12.copyWith(
                                  color: AppColors.onPrimary,
                                ),
                              ),
                            ],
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
                            GlassBadge(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  HugeIcon(
                                    icon: HugeIcons.strokeRoundedStopWatch,
                                    size: 13.sp,
                                    color: AppColors.onPrimary,
                                  ),
                                  const AppSizedBox(width: 4),
                                  Text(
                                    LocaleKeys.homeMinutesShort.tr(
                                      namedArgs: {'minutes': '$totalMinutes'},
                                    ),
                                    style: AppTextStyles.semiBold12.copyWith(
                                      color: AppColors.onPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const AppSizedBox(width: 6),
                            GlassCircleButton(
                              size: 34.w,
                              onTap: onFavoriteTap,
                              child: isFavorite
                                  ? Icon(
                                      Icons.favorite_rounded,
                                      size: 18.sp,
                                      color: AppColors.favoriteHeart,
                                    )
                                  : HugeIcon(
                                      icon: HugeIcons.strokeRoundedFavourite,
                                      size: 17.sp,
                                      color: AppColors.onPrimary,
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Details & Primary CTA
                if (isBounded) Expanded(child: details) else details,
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildRecipeImage() {
    return AppRecipeImage(imageUrl: imageUrl);
  }
}
