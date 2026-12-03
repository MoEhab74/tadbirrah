import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:tadbirrah/core/functions/animated_snack_bar.dart';
import 'package:tadbirrah/core/routing/app_routes.dart';
import 'package:tadbirrah/core/shared/household/cubit/household_cubit.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/widgets/app_shimmer.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/features/favorites/presentation/manager/cubit/favorites_cubit.dart';
import 'package:tadbirrah/features/favorites/presentation/widgets/favorite_recipe_card.dart';
import 'package:tadbirrah/features/favorites/presentation/widgets/favorites_category_filter_bar.dart';
import 'package:tadbirrah/features/favorites/presentation/widgets/favorites_empty_state.dart';
import 'package:tadbirrah/features/favorites/presentation/widgets/favorites_header_section.dart';
import 'package:tadbirrah/features/favorites/presentation/widgets/favorites_readiness_card.dart';

class FavoritesView extends StatelessWidget {
  const FavoritesView({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FavoritesCubit>();
    final householdName =
        context.watch<HouseholdCubit>().state.household?.name;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocConsumer<FavoritesCubit, FavoritesState>(
          listenWhen: (prev, curr) =>
              curr.errorMessage != null &&
              prev.errorMessage != curr.errorMessage,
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
                          return FavoriteRecipeCard(
                            item: item,
                            onRemoveFavorite: () {
                              cubit.removeFavorite(item.recipe.id);
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    behavior: SnackBarBehavior.floating,
                                    margin: EdgeInsetsDirectional.fromSTEB(
                                      16.w,
                                      0,
                                      16.w,
                                      90.h,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14.r),
                                    ),
                                    content: Text(
                                      'تمت إزالة "${item.recipe.nameAr}" من المفضلة',
                                      style: AppTextStyles.semiBold12.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                                    action: SnackBarAction(
                                      label: 'تراجع',
                                      textColor: AppColors.primaryFixedDim,
                                      onPressed: () =>
                                          cubit.restoreFavorite(item),
                                    ),
                                  ),
                                );
                            },
                            onViewRecipeTap: () {},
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
