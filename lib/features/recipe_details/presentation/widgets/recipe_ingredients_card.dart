import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/features/home/data/models/recipe_ingredient_model.dart';
import 'package:tadbirrah/features/recipe_details/presentation/manager/cubit/recipe_details_cubit.dart';

class RecipeIngredientsCard extends StatelessWidget {
  final RecipeDetailsState state;
  final VoidCallback onAddMissingToShoppingTap;

  const RecipeIngredientsCard({
    super.key,
    required this.state,
    required this.onAddMissingToShoppingTap,
  });

  @override
  Widget build(BuildContext context) {
    final ingredients = state.recipe?.ingredients ?? const [];

    return Container(
      padding: EdgeInsetsDirectional.all(16.w),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: context.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                LocaleKeys.recipeIngredientsTitle.tr(),
                style: AppTextStyles.semiBold16.copyWith(
                  color: context.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextButton(
                onPressed: onAddMissingToShoppingTap,
                style: TextButton.styleFrom(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: 8.w,
                    vertical: 4.h,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  state.areMissingItemsInShopping
                      ? LocaleKeys.recipeInShoppingList.tr()
                      : LocaleKeys.recipeAddMissingToShopping.tr(),
                  style: AppTextStyles.semiBold12.copyWith(
                    color: state.areMissingItemsInShopping
                        ? context.oliveBadgeText
                        : context.accentPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const AppSizedBox(height: 8),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: ingredients.length,
            separatorBuilder: (_, __) => Divider(
              height: 1,
              color: context.subtleDivider,
            ),
            itemBuilder: (context, index) {
              final ing = ingredients[index];
              final isAvailable = state.isIngredientAvailable(ing);
              final qtyText = _formatQuantity(state.scaledQuantity(ing));
              final haveQty = state.pantryQuantity(ing);
              final missingQty = state.missingQuantity(ing);
              final costEgp = state.missingIngredientCostEgp(ing);

              // Show partial hint if user has some in pantry, just not enough.
              String? partialHint;
              if (!isAvailable && haveQty > 0) {
                partialHint = LocaleKeys.recipePartialPantryHint.tr(
                  namedArgs: {
                    'have': '${_formatQuantity(haveQty)} ${ing.unit}',
                    'need': '${_formatQuantity(missingQty)} ${ing.unit}',
                  },
                );
              }

              return _IngredientRow(
                ingredient: ing,
                isAvailable: isAvailable,
                quantityLabel: '$qtyText ${ing.unit}',
                partialHint: partialHint,
                costEgp: costEgp,
              );
            },
          ),
        ],
      ),
    );
  }

  /// Formats scaled quantity cleanly (e.g. 1.0 -> "1", 0.5 -> "0.5", 1.25 -> "1.25").
  String _formatQuantity(double value) {
    final rounded = (value * 4).round() / 4;
    if (rounded == rounded.roundToDouble()) {
      return rounded.toInt().toString();
    }
    return rounded.toString();
  }
}

class _IngredientRow extends StatelessWidget {
  final RecipeIngredientModel ingredient;
  final bool isAvailable;
  final String quantityLabel;
  final String? partialHint;
  final int costEgp;

  const _IngredientRow({
    required this.ingredient,
    required this.isAvailable,
    required this.quantityLabel,
    this.partialHint,
    required this.costEgp,
  });

  @override
  Widget build(BuildContext context) {
    final name = ingredient.ingredient?.nameAr ?? '';
    final hasSubstitute = ingredient.substituteNote != null &&
        ingredient.substituteNote!.trim().isNotEmpty;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 11.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status indicator circle (✓ or !)
          Container(
            width: 24.w,
            height: 24.w,
            margin: EdgeInsetsDirectional.only(top: 2.h),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isAvailable
                  ? context.oliveBadgeBg
                  : context.containerSurface,
            ),
            child: Icon(
              isAvailable ? Icons.check_rounded : Icons.priority_high_rounded,
              size: 14.sp,
              color: isAvailable
                  ? context.oliveBadgeText
                  : context.accentPrimary,
            ),
          ),
          const AppSizedBox(width: 10),

          // Name, optional badge, quantity, and substitute note
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6.w,
                  children: [
                    Text(
                      name,
                      style: AppTextStyles.semiBold14.copyWith(
                        color: context.textPrimary,
                      ),
                    ),
                    if (ingredient.isOptional)
                      Container(
                        padding: EdgeInsetsDirectional.symmetric(
                          horizontal: 7.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: context.softSurface,
                          borderRadius: BorderRadius.circular(100.r),
                          border: Border.all(color: context.cardBorder),
                        ),
                        child: Text(
                          LocaleKeys.recipeOptionalBadge.tr(),
                          style: AppTextStyles.regular12.copyWith(
                            fontSize: 10.sp,
                            color: context.textSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
                const AppSizedBox(height: 2),
                Text(
                  quantityLabel,
                  style: AppTextStyles.regular12.copyWith(
                    color: context.textSecondary,
                  ),
                ),
                if (partialHint != null) ...[
                  const AppSizedBox(height: 3),
                  Text(
                    partialHint!,
                    style: AppTextStyles.semiBold12.copyWith(
                      fontSize: 11.sp,
                      color: context.accentPrimary,
                    ),
                  ),
                ],
                if (hasSubstitute) ...[
                  const AppSizedBox(height: 4),
                  Text(
                    LocaleKeys.recipeSubstitutePrefix.tr(
                      namedArgs: {'note': ingredient.substituteNote!.trim()},
                    ),
                    style: AppTextStyles.regular12.copyWith(
                      fontSize: 11.sp,
                      color: context.accentSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const AppSizedBox(width: 8),

          // Right status pill (Available vs Missing + Cost)
          Container(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: 10.w,
              vertical: 5.h,
            ),
            decoration: BoxDecoration(
              color: isAvailable ? context.softSurface : context.containerSurface,
              borderRadius: BorderRadius.circular(100.r),
            ),
            child: Text(
              isAvailable
                  ? LocaleKeys.recipeAvailableStatus.tr()
                  : LocaleKeys.recipeMissingStatus.tr(
                      namedArgs: {'cost': '$costEgp'},
                    ),
              style: AppTextStyles.semiBold12.copyWith(
                fontSize: 11.sp,
                color: isAvailable
                    ? context.oliveBadgeText
                    : context.accentPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
