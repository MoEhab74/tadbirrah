import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:tadbirrah/core/functions/animated_snack_bar.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/routing/app_routes.dart';
import 'package:tadbirrah/core/shared/household/cubit/household_cubit.dart';
import 'package:tadbirrah/core/widgets/app_offline_widget.dart';
import 'package:tadbirrah/core/widgets/app_shimmer.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/features/favorites/presentation/manager/cubit/favorites_cubit.dart';
import 'package:tadbirrah/features/favorites/presentation/widgets/favorite_recipe_card.dart';
import 'package:tadbirrah/features/favorites/presentation/widgets/favorites_category_filter_bar.dart';
import 'package:tadbirrah/features/favorites/presentation/widgets/favorites_empty_state.dart';
import 'package:tadbirrah/features/favorites/presentation/widgets/favorites_header_section.dart';
import 'package:tadbirrah/features/favorites/presentation/widgets/favorites_readiness_card.dart';
import 'package:tadbirrah/features/recipe_details/presentation/widgets/recipe_open_container.dart';

class FavoritesView extends StatelessWidget {
  const FavoritesView({super.key});

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    final cubit = context.read<FavoritesCubit>();
    final householdName =
        context.watch<HouseholdCubit>().state.household?.name;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocConsumer<FavoritesCubit, FavoritesState>(
          listenWhen: (prev, curr) =>
              curr.errorMessage != null &&
              prev.errorMessage != curr.errorMessage &&
              curr.favorites.isNotEmpty,
          listener: (context, state) {
            if (state.errorMessage != null) {
              AppSnackBar.showError(context, message: state.errorMessage!);
            }
          },
          builder: (context, state) {
            final items = state.filteredFavorites;
            final familyName = householdName ?? state.familyName;

            return RefreshIndicator(
              onRefresh: cubit.loadFavorites,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding:
                    EdgeInsetsDirectional.fromSTEB(16.w, 14.h, 16.w, 120.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FavoritesHeaderSection(
                      familyName: familyName,
                      totalCount: state.totalCount,
                    ),
                    const AppSizedBox(height: 16),

                    if (state.status == FavoritesStatus.loading &&
                        state.favorites.isEmpty)
                      const Column(
                        children: [
                          RecipeCardSkeleton(imageHeight: 165),
                          AppSizedBox(height: 14),
                          RecipeCardSkeleton(imageHeight: 165),
                        ],
                      )
                    else if (state.status == FavoritesStatus.failure &&
                        state.favorites.isEmpty)
                      AppOfflineWidget(
                        subtitle: LocaleKeys.favoritesOfflineSubtitle.tr(),
                        onRetry: cubit.loadFavorites,
                        secondaryActionLabel:
                            LocaleKeys.familyOpenKitchenOffline.tr(),
                        onSecondaryAction: () => context.go(AppRoutes.kitchen),
                      )
                    else if (state.favorites.isEmpty)
                      FavoritesEmptyState(
                        onExploreTap: () => context.go(AppRoutes.home),
                      )
                    else ...[
                      FavoritesReadinessCard(
                        readyCount: state.readyToCookCount,
                        totalCount: state.totalCount,
                        readinessPercent: state.readinessPercent,
                      ),
                      if (state.categoryCounts.length > 1) ...[
                        const AppSizedBox(height: 14),
                        FavoritesCategoryFilterBar(
                          categoryCounts: state.categoryCounts,
                          selectedCategory: state.selectedCategory,
                          onSelected: cubit.selectCategory,
                        ),
                      ],
                      const AppSizedBox(height: 16),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: items.length,
                        separatorBuilder: (_, __) =>
                            const AppSizedBox(height: 14),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return RecipeOpenContainer(
                            recipe: item.recipe,
                            closedBuilder: (openContainer) =>
                                FavoriteRecipeCard(
                              item: item,
                              hasNote: state.recipeIdsWithNotes
                                  .contains(item.recipe.id),
                              onRemoveFavorite: () {
                                cubit.removeFavorite(item.recipe.id);
                                AppSnackBar.showUndo(
                                  context,
                                  message: LocaleKeys.favoritesRemovedMessage.tr(
                                    namedArgs: {'name': item.recipe.nameAr},
                                  ),
                                  onUndo: () => cubit.restoreFavorite(item),
                                );
                              },
                              onViewRecipeTap: openContainer,
                            ),
                          );
                        },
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
