import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:tadbirrah/core/routing/app_routes.dart';
import 'package:tadbirrah/core/shared/household/cubit/household_cubit.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/core/widgets/family_top_bar.dart';
import 'package:tadbirrah/features/home/presentation/widgets/home_budget_card.dart';
import 'package:tadbirrah/features/home/presentation/widgets/home_kitchen_preview_card.dart';
import 'package:tadbirrah/features/home/presentation/widgets/home_quick_actions_row.dart';
import 'package:tadbirrah/features/home/presentation/widgets/recipe_suggestion_card.dart';
import 'package:tadbirrah/features/home/presentation/widgets/refresh_suggestions_card.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final household = context.watch<HouseholdCubit>().state.household;
    final familyName = household?.name ?? 'بيتنا';
    final dailyBudget = household?.dailyBudget.round() ?? 150;
    final familySize = household?.familySize ?? 4;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsetsDirectional.only(top: 14.h, bottom: 120.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Shared Top Bar + Budget Card
              Padding(
                padding: EdgeInsetsDirectional.symmetric(horizontal: 16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FamilyTopBar(familyName: familyName),
                    const AppSizedBox(height: 16),
                    HomeBudgetCard(
                      dailyBudget: dailyBudget,
                      familySize: familySize,
                      onEditBudgetTap: () {},
                    ),
                    const AppSizedBox(height: 20),

                    // 2. Today's Suggestions Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'اقتراحات النهارده',
                          style: AppTextStyles.semiBold20.copyWith(
                            color: AppColors.onSurface,
                          ),
                        ),
                        Container(
                          padding: EdgeInsetsDirectional.symmetric(
                            horizontal: 10.w,
                            vertical: 5.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.tertiaryFixed.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(100.r),
                          ),
                          child: Text(
                            '3 وصفات متاحة',
                            style: AppTextStyles.semiBold12.copyWith(
                              color: AppColors.onTertiaryFixedVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const AppSizedBox(height: 12),

              // 3. Horizontal Recipe Suggestions Carousel
              const _RecipesCarousel(),
              const AppSizedBox(height: 16),

              // 4. Shuffle Suggestions + Kitchen Preview + Quick Actions
              Padding(
                padding: EdgeInsetsDirectional.symmetric(horizontal: 16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    RefreshSuggestionsCard(onTap: () {}),
                    const AppSizedBox(height: 16),
                    HomeKitchenPreviewCard(
                      totalPantryItems: 8,
                      previewItems: const [
                        'طماطم (2 كجم)',
                        'فراخ (1.5 كجم)',
                        'أرز مصري (1 كجم)',
                        'بطاطس (2 كجم)',
                      ],
                      onOpenKitchenTap: () => context.go(AppRoutes.kitchen),
                    ),
                    const AppSizedBox(height: 16),
                    HomeQuickActionsRow(
                      totalRecipesCount: 36,
                      onAllRecipesTap: () {},
                      onFamilyVotingTap: () {},
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecipesCarousel extends StatefulWidget {
  const _RecipesCarousel();

  @override
  State<_RecipesCarousel> createState() => _RecipesCarouselState();
}

class _RecipesCarouselState extends State<_RecipesCarousel> {
  final _pageController = PageController(viewportFraction: 0.82);

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 312.h,
      child: PageView.builder(
        controller: _pageController,
        itemCount: 3,
        itemBuilder: (context, index) {
          return AnimatedBuilder(
            animation: _pageController,
            child: RecipeSuggestionCard(
              title: 'صينية بطاطس بالفراخ بالفرن',
              matchPercent: 90,
              totalMinutes: 45,
              availableCount: 6,
              totalIngredientsCount: 7,
              missingCostEgp: 85,
              onFavoriteTap: () {},
              onViewRecipeTap: () {},
            ),
            builder: (context, child) {
              final page = _pageController.hasClients &&
                      _pageController.position.haveDimensions
                  ? (_pageController.page ?? 0.0)
                  : 0.0;
              final distance = (page - index).abs().clamp(0.0, 1.0);
              final scale = 1.0 - (distance * 0.10);
              final opacity = 1.0 - (distance * 0.22);

              return Transform.scale(
                scale: scale,
                child: Opacity(
                  opacity: opacity,
                  child: Padding(
                    padding: EdgeInsetsDirectional.symmetric(vertical: 8.h),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22.r),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.roastedEspresso.withValues(
                              alpha: 0.10 * (1 - distance),
                            ),
                            blurRadius: 18 * (1 - distance),
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: child,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
