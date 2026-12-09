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
import 'package:tadbirrah/features/home/data/models/recommended_recipe_model.dart';

class FavoriteRecipeCard extends StatelessWidget {
  const FavoriteRecipeCard({
    super.key,
    required this.item,
    this.onRemoveFavorite,
    this.onViewRecipeTap,
  });

  final RecommendedRecipeModel item;
  final VoidCallback? onRemoveFavorite;
  final VoidCallback? onViewRecipeTap;

  String get _missingSummary {
    final names = item.missingIngredientNames;
    if (names.isEmpty) return '';
    if (names.length <= 3) {
      return LocaleKeys.favoritesMissingPrefix.tr(
        namedArgs: {'items': names.join('، ')},
      );
    }
    final remaining = names.length - 3;
    return LocaleKeys.favoritesMissingMore.tr(
      namedArgs: {
        'items': names.take(3).join('، '),
        'count': '$remaining',
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    final recipe = item.recipe;
    final isReady = item.isReadyFromPantry;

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
            // Recipe Image + Top Overlay Badges (matching Home RecipeSuggestionCard)
            SizedBox(
              height: 165.h,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  recipe.imageUrl != null && recipe.imageUrl!.isNotEmpty
                      ? Image.network(
                          recipe.imageUrl!,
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
                          namedArgs: {'percent': '${item.matchPercent}'},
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
                                  namedArgs: {
                                    'minutes': '${recipe.totalTimeMin}',
                                  },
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
                          onTap: onRemoveFavorite,
                          borderRadius: BorderRadius.circular(100.r),
                          child: Container(
                            width: 34.w,
                            height: 34.w,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.92),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Icon(
                                Icons.favorite_rounded,
                                size: 18.sp,
                                color: AppColors.error,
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

            // Details, Pantry Status Pill & Primary CTA
            Padding(
              padding: EdgeInsetsDirectional.all(14.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.nameAr,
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
                            'available': '${item.availableCount}',
                            'total': '${item.totalRequiredCount}',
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
                          isReady
                              ? LocaleKeys.homeReadyFromPantry.tr()
                              : LocaleKeys.homeMissingCostApprox.tr(
                                  namedArgs: {'cost': '${item.missingCostEgp}'},
                                ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.semiBold12.copyWith(
                            color: isReady
                                ? (context.isDarkMode
                                    ? AppColors.tertiaryFixedDim
                                    : AppColors.tertiary)
                                : context.accentPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const AppSizedBox(height: 10),

                  // Readiness / Missing Ingredients Pill
                  if (isReady)
                    Container(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: 10.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: context.oliveBadgeBg,
                        borderRadius: BorderRadius.circular(100.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            size: 15.sp,
                            color: context.oliveBadgeText,
                          ),
                          const AppSizedBox(width: 6),
                          Text(
                            LocaleKeys.favoritesReadyToCookNow.tr(),
                            style: AppTextStyles.semiBold12.copyWith(
                              color: context.oliveBadgeText,
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (_missingSummary.isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: 10.w,
                        vertical: 7.h,
                      ),
                      decoration: BoxDecoration(
                        color: context.softSurface,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        children: [
                          HugeIcon(
                            icon: HugeIcons.strokeRoundedShoppingBasket01,
                            size: 15.sp,
                            color: context.accentPrimary,
                          ),
                          const AppSizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _missingSummary,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.semiBold12.copyWith(
                                color: context.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  const AppSizedBox(height: 12),
                  AppButton(
                    text: LocaleKeys.homeViewRecipeCta.tr(),
                    height: 50.h,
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
