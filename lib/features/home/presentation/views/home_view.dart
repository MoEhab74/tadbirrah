import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:tadbirrah/core/functions/animated_snack_bar.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/routing/app_routes.dart';
import 'package:tadbirrah/core/services/get_it_service.dart';
import 'package:tadbirrah/core/services/local_notification_service.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_offline_widget.dart';
import 'package:tadbirrah/core/widgets/app_shimmer.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/core/widgets/family_top_bar.dart';
import 'package:tadbirrah/features/home/data/models/recommended_recipe_model.dart';
import 'package:tadbirrah/features/home/presentation/manager/cubit/home_cubit.dart';
import 'package:tadbirrah/features/home/presentation/widgets/edit_budget_bottom_sheet.dart';
import 'package:tadbirrah/features/home/presentation/widgets/home_budget_card.dart';
import 'package:tadbirrah/features/home/presentation/widgets/home_kitchen_preview_card.dart';
import 'package:tadbirrah/features/home/presentation/widgets/home_quick_actions_row.dart';
import 'package:tadbirrah/features/home/presentation/widgets/recipe_suggestion_card.dart';
import 'package:tadbirrah/features/home/presentation/widgets/refresh_suggestions_card.dart';
import 'package:tadbirrah/features/recipe_details/presentation/widgets/recipe_open_container.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    final cubit = context.read<HomeCubit>();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocConsumer<HomeCubit, HomeState>(
          listenWhen: (prev, curr) =>
              curr.errorMessage != null &&
              prev.errorMessage != curr.errorMessage &&
              curr.recommendedRecipes.isNotEmpty,
          listener: (context, state) {
            if (state.errorMessage != null) {
              AppSnackBar.showError(context, message: state.errorMessage!);
            }
          },
          builder: (context, state) {
            final suggestions = state.visibleSuggestions;
            final isOfflineFailure =
                state.status == HomeStatus.failure && suggestions.isEmpty;

            return RefreshIndicator(
              onRefresh: cubit.loadHomeData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsetsDirectional.only(top: 14.h, bottom: 120.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Shared Top Bar
                    Padding(
                      padding:
                          EdgeInsetsDirectional.symmetric(horizontal: 16.w),
                      child: FamilyTopBar(
                        familyName: state.familyName,
                        onNotificationsTap: () async {
                          final notifier = getIt<LocalNotificationService>();
                          await notifier.requestPermissions();
                          await notifier.scheduleAt(
                            id: 9999,
                            title: 'تجربة تدبيرة 🍲',
                            body: 'الإشعار المجدول شغال زي الفل بتوقيت جهازك!',
                            scheduledDate:
                                DateTime.now().add(const Duration(seconds: 5)),
                            payload: 'kitchen',
                          );
                        },
                      ),
                    ),

                    if (isOfflineFailure)
                      Padding(
                        padding: EdgeInsetsDirectional.symmetric(
                          horizontal: 16.w,
                        ),
                        child: AppOfflineWidget(
                          subtitle: LocaleKeys.homeOfflineSubtitle.tr(),
                          onRetry: cubit.loadHomeData,
                          secondaryActionLabel:
                              LocaleKeys.familyOpenKitchenOffline.tr(),
                          onSecondaryAction: () =>
                              context.go(AppRoutes.kitchen),
                        ),
                      )
                    else ...[
                      // Budget Card + Today's Suggestions Header
                      Padding(
                        padding: EdgeInsetsDirectional.symmetric(
                          horizontal: 16.w,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const AppSizedBox(height: 16),
                            HomeBudgetCard(
                              dailyBudget: state.effectiveBudget,
                              familySize: state.familySize,
                              onEditBudgetTap: () => EditBudgetBottomSheet.show(
                                context,
                                currentBudget: state.effectiveBudget,
                                onBudgetSelected: cubit.updateDailyBudget,
                              ),
                            ),
                            const AppSizedBox(height: 20),

                            // 2. Today's Suggestions Header
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  LocaleKeys.homeTodaySuggestions.tr(),
                                  style: AppTextStyles.semiBold20.copyWith(
                                    color: context.textPrimary,
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsetsDirectional.symmetric(
                                    horizontal: 10.w,
                                    vertical: 5.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: context.oliveBadgeBg,
                                    borderRadius: BorderRadius.circular(100.r),
                                  ),
                                  child: Text(
                                    LocaleKeys.homeSuitableRecipesCount.tr(
                                      namedArgs: {
                                        'count':
                                            '${state.recommendedRecipes.length}',
                                      },
                                    ),
                                    style: AppTextStyles.semiBold12.copyWith(
                                      color: context.oliveBadgeText,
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
                      if (state.status == HomeStatus.loading &&
                          suggestions.isEmpty)
                        Padding(
                          padding: EdgeInsetsDirectional.symmetric(
                            horizontal: 24.w,
                          ),
                          child: const RecipeCardSkeleton(imageHeight: 150),
                        )
                      else if (suggestions.isEmpty)
                        Padding(
                          padding: EdgeInsetsDirectional.symmetric(
                            horizontal: 20.w,
                            vertical: 32.h,
                          ),
                          child: Text(
                            LocaleKeys.homeNoSuggestions.tr(),
                            textAlign: TextAlign.center,
                            style: AppTextStyles.semiBold14.copyWith(
                              color: context.textSecondary,
                            ),
                          ),
                        )
                      else
                        _RecipesCarousel(
                          suggestions: suggestions,
                          favoriteIds: state.favoriteRecipeIds,
                          onFavoriteTap: cubit.toggleFavorite,
                        ),
                      const AppSizedBox(height: 16),

                      // 4. Shuffle Suggestions + Kitchen Preview + Quick Actions
                      Padding(
                        padding: EdgeInsetsDirectional.symmetric(
                          horizontal: 16.w,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            RefreshSuggestionsCard(
                              onTap: cubit.shuffleSuggestions,
                            ),
                            const AppSizedBox(height: 16),
                            HomeKitchenPreviewCard(
                              totalPantryItems: state.pantryItems.length,
                              previewItems: state.previewPantryLabels,
                              onOpenKitchenTap: () =>
                                  context.go(AppRoutes.kitchen),
                            ),
                            const AppSizedBox(height: 16),
                            HomeQuickActionsRow(
                              onMealHistoryTap: () =>
                                  context.push(AppRoutes.mealHistory),
                              onFamilyVotingTap: () => context.go(
                                '${AppRoutes.family}?tab=voting&t=${DateTime.now().millisecondsSinceEpoch}',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RecipesCarousel extends StatefulWidget {
  const _RecipesCarousel({
    required this.suggestions,
    required this.favoriteIds,
    required this.onFavoriteTap,
  });

  final List<RecommendedRecipeModel> suggestions;
  final Set<String> favoriteIds;
  final ValueChanged<String> onFavoriteTap;

  @override
  State<_RecipesCarousel> createState() => _RecipesCarouselState();
}

class _RecipesCarouselState extends State<_RecipesCarousel> {
  late final PageController _pageController;
  late int _currentIndex;

  int get _defaultPage => widget.suggestions.length >= 3 ? 1 : 0;

  @override
  void initState() {
    super.initState();
    _currentIndex = _defaultPage;
    _pageController = PageController(
      viewportFraction: 0.82,
      initialPage: _currentIndex,
    );
  }

  // We use didUpdateWidget to reset the page index when the suggestions list changes
  @override
  void didUpdateWidget(covariant _RecipesCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.suggestions != widget.suggestions &&
        _pageController.hasClients) {
      final target = _defaultPage;
      _currentIndex = target;
      _pageController.animateToPage(
        target,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasRescueBadge = widget.suggestions.any(
      (item) => item.rescuedIngredientNames.isNotEmpty,
    );
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final extraTextHeight = ((textScale - 1.0).clamp(0.0, 1.0)) * 68.h;
    final carouselHeight = (hasRescueBadge ? 346.h : 314.h) + extraTextHeight;

    return Column(
      children: [
        SizedBox(
          height: carouselHeight,
          child: PageView.builder(
            controller: _pageController,
            itemCount: widget.suggestions.length,
            onPageChanged: (index) => setState(() => _currentIndex = index),
            itemBuilder: (context, index) {
              final item = widget.suggestions[index];
              final recipe = item.recipe;
              final isFav = widget.favoriteIds.contains(recipe.id);

              return AnimatedBuilder(
                animation: _pageController,
                child: RecipeOpenContainer(
                  recipe: recipe,
                  closedBuilder: (openContainer) => RecipeSuggestionCard(
                    title: recipe.nameAr,
                    matchPercent: item.matchPercent,
                    totalMinutes: recipe.totalTimeMin,
                    availableCount: item.availableCount,
                    totalIngredientsCount: item.totalRequiredCount,
                    missingCostEgp: item.missingCostEgp,
                    imageUrl: recipe.imageUrl,
                    rescuedIngredientNames: item.rescuedIngredientNames,
                    isFavorite: isFav,
                    onFavoriteTap: () => widget.onFavoriteTap(recipe.id),
                    onViewRecipeTap: openContainer,
                  ),
                ),
                builder: (context, child) {
                  final page = _pageController.hasClients &&
                          _pageController.position.haveDimensions
                      ? (_pageController.page ?? _currentIndex.toDouble())
                      : _currentIndex.toDouble();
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
        ),
        if (widget.suggestions.length > 1) ...[
          const AppSizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(widget.suggestions.length, (index) {
              final isActive = index == _currentIndex;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                margin: EdgeInsets.symmetric(horizontal: 3.w),
                width: isActive ? 20.w : 7.w,
                height: 7.h,
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.primary
                      : AppColors.outlineVariant.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(100.r),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}
