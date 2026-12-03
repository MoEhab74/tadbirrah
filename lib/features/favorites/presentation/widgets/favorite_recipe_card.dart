import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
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
      return 'ناقصك: ${names.join('، ')}';
    }
    final remaining = names.length - 3;
    return 'ناقصك: ${names.take(3).join('، ')} و+$remaining غيرهم';
  }

  @override
  Widget build(BuildContext context) {
    final recipe = item.recipe;
    final isReady = item.isReadyFromPantry;

    return GestureDetector(
      onTap: onViewRecipeTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(
            color: AppColors.outlineVariant.withValues(alpha: 0.45),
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
                        '${item.matchPercent}٪ من مطبخك',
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
                                '${recipe.totalTimeMin} دقيقة',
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
                      color: AppColors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const AppSizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        'متوفر ${item.availableCount} من ${item.totalRequiredCount} مكونات',
                        style: AppTextStyles.regular12.copyWith(
                          color: AppColors.onSurfaceVariant,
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
                              ? 'جاهزة من مطبخك (٠ ج.م)'
                              : 'نواقصها ~${item.missingCostEgp} ج.م',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.semiBold12.copyWith(
                            color: isReady
                                ? AppColors.tertiary
                                : AppColors.primary,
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
                        color: AppColors.tertiaryFixed.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(100.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            size: 15.sp,
                            color: AppColors.tertiary,
                          ),
                          const AppSizedBox(width: 6),
                          Text(
                            'جاهزة للطبخ فوراً',
                            style: AppTextStyles.semiBold12.copyWith(
                              color: AppColors.onTertiaryFixedVariant,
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
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        children: [
                          HugeIcon(
                            icon: HugeIcons.strokeRoundedShoppingBasket01,
                            size: 15.sp,
                            color: AppColors.primary,
                          ),
                          const AppSizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _missingSummary,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.semiBold12.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  const AppSizedBox(height: 12),
                  AppButton(
                    text: 'شوفي الطريقة والمقادير',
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
