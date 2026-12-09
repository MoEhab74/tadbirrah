import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';

class RecipeDetailsHero extends StatelessWidget {
  final String? imageUrl;
  final int matchPercent;
  final int totalMinutes;
  final String category;
  final bool isFavorite;
  final VoidCallback onBackTap;
  final VoidCallback onFavoriteTap;

  const RecipeDetailsHero({
    super.key,
    required this.imageUrl,
    required this.matchPercent,
    required this.totalMinutes,
    required this.category,
    required this.isFavorite,
    required this.onBackTap,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = imageUrl != null && imageUrl!.trim().isNotEmpty;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24.r),
      child: SizedBox(
        height: 215.h,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background image wrapped in Hero for smooth transition from cards
            _buildHeroImage(hasImage),

            // Subtle dark scrim at top & bottom for readability
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.25),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.45),
                  ],
                  stops: const [0.0, 0.45, 1.0],
                ),
              ),
            ),

            // Floating Top Buttons (Back + Favorite)
            Positioned(
              top: 14.h,
              left: 14.w,
              right: 14.w,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _CircleActionButton(
                    onTap: onBackTap,
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 17.sp,
                      color: AppColors.onSurface,
                    ),
                  ),
                  _CircleActionButton(
                    onTap: onFavoriteTap,
                    child: Icon(
                      isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 19.sp,
                      color: isFavorite ? AppColors.error : AppColors.onSurface,
                    ),
                  ),
                ],
              ),
            ),

            // Floating Bottom Badges (Match % + Time & Category)
            Positioned(
              bottom: 12.h,
              left: 14.w,
              right: 14.w,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: 11.w,
                      vertical: 5.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                    child: Text(
                      LocaleKeys.recipeMatchBadge.tr(
                        namedArgs: {'percent': '$matchPercent'},
                      ),
                      style: AppTextStyles.semiBold12.copyWith(
                        color: AppColors.onTertiaryFixedVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: 11.w,
                      vertical: 5.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.42),
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                    child: Text(
                      LocaleKeys.recipeTimeCategory.tr(
                        namedArgs: {
                          'minutes': '$totalMinutes',
                          'category': LocaleKeys.translateCategory(category),
                        },
                      ),
                      style: AppTextStyles.semiBold12.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildHeroImage(bool hasImage) {
    return hasImage
        ? CachedNetworkImage(
            imageUrl: imageUrl!,
            fit: BoxFit.cover,
            placeholder: (_, __) => const _HeroFallback(),
            errorWidget: (_, __, ___) => const _HeroFallback(),
          )
        : const _HeroFallback();
  }
}

class _HeroFallback extends StatelessWidget {
  const _HeroFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            Color(0xFF5C2C1D),
            AppColors.spicedRust,
            AppColors.burntTerracotta,
          ],
        ),
      ),
      child: Center(
        child: Container(
          width: 64.w,
          height: 64.w,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
          ),
          child: Icon(
            Icons.restaurant_menu_rounded,
            size: 32.sp,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  final VoidCallback onTap;
  final Widget child;

  const _CircleActionButton({
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      elevation: 1,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 38.w,
          height: 38.w,
          child: Center(child: child),
        ),
      ),
    );
  }
}
