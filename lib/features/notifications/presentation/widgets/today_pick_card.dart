import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_recipe_image.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/features/home/data/models/recommended_recipe_model.dart';

class TodayPickCard extends StatelessWidget {
  const TodayPickCard({super.key, 
    required this.recommendation,
    required this.onTap,
  });

  final RecommendedRecipeModel recommendation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final recipe = recommendation.recipe;
    final isReady = recommendation.missingCostEgp <= 0;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18.r),
      child: Container(
        padding: EdgeInsetsDirectional.all(12.r),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: context.cardBorder),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14.r),
              child: SizedBox(
                width: 68.w,
                height: 68.w,
                child: AppRecipeImage(imageUrl: recipe.imageUrl),
              ),
            ),
            const AppSizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.nameAr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.semiBold14.copyWith(
                      color: context.textPrimary,
                    ),
                  ),
                  const AppSizedBox(height: 4),
                  Text(
                    isReady
                        ? LocaleKeys.homeReadyFromPantry.tr()
                        : LocaleKeys.homeMissingCostApprox.tr(
                            namedArgs: {
                              'cost': '${recommendation.missingCostEgp}',
                            },
                          ),
                    style: AppTextStyles.semiBold12.copyWith(
                      color: isReady
                          ? (context.isDarkMode
                              ? AppColors.tertiaryFixedDim
                              : AppColors.tertiary)
                          : context.accentPrimary,
                    ),
                  ),
                  const AppSizedBox(height: 2),
                  Text(
                    '${LocaleKeys.homeMatchFromKitchen.tr(namedArgs: {
                          'percent': '${recommendation.matchPercent}'
                        })} • ${LocaleKeys.homeMinutesShort.tr(namedArgs: {
                          'minutes': '${recipe.totalTimeMin}'
                        })}',
                    style: AppTextStyles.regular12.copyWith(
                      fontSize: 11.sp,
                      color: context.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const AppSizedBox(width: 6),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14.sp,
              color: context.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
