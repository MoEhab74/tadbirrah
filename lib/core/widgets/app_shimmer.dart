import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

/// Custom Shimmer wrapper using AnimationController + ShaderMask + LinearGradient.
/// Wrap any skeleton placeholder tree inside [AppShimmer] to animate a smooth
/// light sweep across it.
class AppShimmer extends StatefulWidget {
  const AppShimmer({
    super.key,
    required this.child,
    this.baseColor,
    this.highlightColor,
    this.duration = const Duration(milliseconds: 1300),
  });

  final Widget child;
  final Color? baseColor;
  final Color? highlightColor;
  final Duration duration;

  @override
  State<AppShimmer> createState() => _AppShimmerState();
}

class _AppShimmerState extends State<AppShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final resolvedBase = widget.baseColor ??
        (context.isDarkMode ? const Color(0xFF3B2D28) : AppColors.shimmerBase);
    final resolvedHighlight = widget.highlightColor ??
        (context.isDarkMode
            ? const Color(0xFF544139)
            : AppColors.shimmerHighlight);

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        // Sweep from -1.0 to +2.0 (reversed in RTL for natural reading direction)
        final raw = _controller.value * 3.0 - 1.0;
        final slidePercent = isRtl ? 1.0 - raw : raw;

        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                resolvedBase,
                resolvedHighlight,
                resolvedBase,
              ],
              stops: const [0.1, 0.5, 0.9],
              transform: _SlidingGradientTransform(slidePercent: slidePercent),
            ).createShader(bounds);
          },
          child: child,
        );
      },
    );
  }
}

class _SlidingGradientTransform extends GradientTransform {
  const _SlidingGradientTransform({required this.slidePercent});

  final double slidePercent;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * slidePercent, 0.0, 0.0);
  }
}

/// Basic rounded placeholder block used inside [AppShimmer].
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = 12,
  });

  final double? width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.isDarkMode
            ? const Color(0xFF3B2D28)
            : AppColors.shimmerBase,
        borderRadius: BorderRadius.circular(borderRadius.r),
      ),
    );
  }
}

/// Skeleton matching [RecipeSuggestionCard] & [FavoriteRecipeCard].
class RecipeCardSkeleton extends StatelessWidget {
  const RecipeCardSkeleton({super.key, this.imageHeight = 150});

  final double imageHeight;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerBox(
              width: double.infinity,
              height: imageHeight.h,
              borderRadius: 0,
            ),
            Padding(
              padding: EdgeInsetsDirectional.all(14.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBox(width: 170.w, height: 18.h, borderRadius: 8),
                  const AppSizedBox(height: 10),
                  ShimmerBox(width: 220.w, height: 13.h, borderRadius: 8),
                  const AppSizedBox(height: 14),
                  ShimmerBox(
                    width: double.infinity,
                    height: 48.h,
                    borderRadius: 14,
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

/// Skeleton list matching [KitchenIngredientCard].
class KitchenListSkeleton extends StatelessWidget {
  const KitchenListSkeleton({super.key, this.itemCount = 4});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Column(
        children: List.generate(itemCount, (index) {
          return Padding(
            padding: EdgeInsetsDirectional.only(
              bottom: index == itemCount - 1 ? 0 : 10.h,
            ),
            child: Container(
              padding: EdgeInsetsDirectional.all(12.r),
              decoration: BoxDecoration(
                color: context.cardBg,
                borderRadius: BorderRadius.circular(18.r),
                border: Border.all(
                  color: context.cardBorder,
                ),
              ),
              child: Row(
                children: [
                  ShimmerBox(width: 50.w, height: 50.w, borderRadius: 14),
                  const AppSizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ShimmerBox(width: 110.w, height: 14.h, borderRadius: 6),
                        const AppSizedBox(height: 8),
                        ShimmerBox(width: 150.w, height: 12.h, borderRadius: 6),
                      ],
                    ),
                  ),
                  const AppSizedBox(width: 10),
                  ShimmerBox(width: 84.w, height: 32.h, borderRadius: 12),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
