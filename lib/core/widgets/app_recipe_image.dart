import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_shimmer.dart';

/// Displays a recipe's Supabase Storage photo with:
/// - A warm themed shimmer loading state while downloading from network.
/// - Graceful fallback to `assets/images/meal.png` (or [fallback]) when
///   [imageUrl] is empty, missing (404), or fails to load.
class AppRecipeImage extends StatelessWidget {
  const AppRecipeImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.fallback,
  });

  final String? imageUrl;
  final BoxFit fit;
  final Widget? fallback;

  static const String _defaultAsset = 'assets/images/meal.png';

  Widget _buildDefault() {
    return fallback ??
        Image.asset(
          _defaultAsset,
          fit: fit,
        );
  }

  Widget _buildLoadingPlaceholder(BuildContext context) {
    final bgColor = context.isDarkMode
        ? const Color(0xFF3B2D28)
        : AppColors.shimmerBase;
    final iconColor = context.isDarkMode
        ? AppColors.textSecondaryDark.withValues(alpha: 0.45)
        : AppColors.textSecondaryLight.withValues(alpha: 0.35);

    return AppShimmer(
      child: Container(
        width: double.infinity,
        height: double.infinity,
        color: bgColor,
        alignment: Alignment.center,
        child: Icon(
          Icons.restaurant_rounded,
          size: 32.sp,
          color: iconColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = imageUrl?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return _buildDefault();
    }

    return CachedNetworkImage(
      imageUrl: trimmed,
      fit: fit,
      fadeInDuration: const Duration(milliseconds: 240),
      placeholder: (ctx, _) => _buildLoadingPlaceholder(ctx),
      errorWidget: (_, __, ___) => _buildDefault(),
    );
  }
}
