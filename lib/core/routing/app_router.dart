// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tadbirrah/core/services/get_it_service.dart';
import 'package:tadbirrah/core/shared/household/cubit/household_cubit.dart';
import 'package:tadbirrah/features/auth/presentation/manager/cubit/auth_cubit.dart';
import 'package:tadbirrah/features/auth/presentation/manager/cubit/forgot_password_cubit.dart';
import 'package:tadbirrah/features/auth/presentation/views/auth_view.dart';
import 'package:tadbirrah/features/auth/presentation/views/forgot_password_view.dart';
import 'package:tadbirrah/features/family/presentation/manager/cubit/family_cubit.dart';
import 'package:tadbirrah/features/family/presentation/views/family_view.dart';
import 'package:tadbirrah/features/favorites/presentation/manager/cubit/favorites_cubit.dart';
import 'package:tadbirrah/features/favorites/presentation/views/favorites_view.dart';
import 'package:tadbirrah/features/household_setup/presentation/manager/cubit/household_setup_cubit.dart';
import 'package:tadbirrah/features/household_setup/presentation/views/household_view.dart';
import 'package:tadbirrah/features/kitchen/presentation/manager/cubit/kitchen_cubit.dart';
import 'package:tadbirrah/features/kitchen/presentation/views/kitchen_view.dart';
import 'package:tadbirrah/features/home/data/models/recipe_model.dart';
import 'package:tadbirrah/features/onboarding/presentation/views/on_boarding_view.dart';
import 'package:tadbirrah/features/recipe_details/presentation/manager/cubit/recipe_details_cubit.dart';
import 'package:tadbirrah/features/recipe_details/presentation/views/recipe_details_view.dart';
import 'package:tadbirrah/features/meal_history/presentation/manager/cubit/meal_history_cubit.dart';
import 'package:tadbirrah/features/meal_history/presentation/views/meal_history_view.dart';
import 'package:tadbirrah/features/notifications/presentation/views/notifications_view.dart';
import 'package:tadbirrah/features/shopping_list/presentation/manager/cubit/shopping_cubit.dart';
import 'package:tadbirrah/features/shopping_list/presentation/views/shopping_list_view.dart';
import '../../features/home/presentation/manager/cubit/home_cubit.dart';
import '../../features/home/presentation/views/home_view.dart';
import 'app_routes.dart';
import 'main_shell_route.dart';

class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

  static late final GoRouter router;

  static void init(String initialLocation) {
    router = GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: initialLocation,
      debugLogDiagnostics: true,
      routes: [
        GoRoute(
          path: '/',
          redirect: (context, state) => AppRoutes.home,
        ),
        GoRoute(
          path: AppRoutes.onboarding,
          builder: (context, state) => const OnBoardingView(),
        ),
        GoRoute(
          path: AppRoutes.auth,
          builder: (context, state) => BlocProvider(
            create: (context) => getIt<AuthCubit>(),
            child: const AuthView(),
          ),
        ),
        GoRoute(
          path: AppRoutes.forgotPassword,
          builder: (context, state) => BlocProvider(
            create: (context) => getIt<ForgotPasswordCubit>(),
            child: const ForgotPasswordView(),
          ),
        ),
        GoRoute(
          path: AppRoutes.householdSetup,
          builder: (context, state) => BlocProvider(
            create: (context) => getIt<HouseholdSetupCubit>(),
            child: const HouseholdView(),
          ),
        ),
        GoRoute(
          path: AppRoutes.recipeDetails,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            final recipe = state.extra as RecipeModel;
            return BlocProvider(
              create: (context) =>
                  getIt<RecipeDetailsCubit>()..loadRecipe(recipe),
              child: const RecipeDetailsView(),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.shoppingList,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => BlocProvider(
            create: (context) => getIt<ShoppingCubit>()..loadItems(),
            child: const ShoppingListView(),
          ),
        ),
        GoRoute(
          path: AppRoutes.mealHistory,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => BlocProvider(
            create: (context) => getIt<MealHistoryCubit>()..loadMealHistory(),
            child: const MealHistoryView(),
          ),
        ),
        GoRoute(
          path: AppRoutes.notifications,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => const NotificationsView(),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return BlocProvider(
              create: (context) => getIt<HouseholdCubit>()..loadHousehold(),
              child: MainShellRoute(navigationShell: navigationShell),
            );
          },
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.home,
                  builder: (context, state) => BlocProvider(
                    create: (context) => getIt<HomeCubit>()..loadHomeData(),
                    child: const HomeView(),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.kitchen,
                  builder: (context, state) => BlocProvider(
                    create: (context) =>
                        getIt<KitchenCubit>()..loadKitchenData(),
                    child: const KitchenView(),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.favorites,
                  builder: (context, state) => BlocProvider(
                    create: (context) =>
                        getIt<FavoritesCubit>()..loadFavorites(),
                    child: const FavoritesView(),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.family,
                  builder: (context, state) {
                    final openVotingTab =
                        state.uri.queryParameters['tab'] == 'voting';
                    final votingRequestId = state.uri.queryParameters['t'];
                    return BlocProvider(
                      create: (context) =>
                          getIt<FamilyCubit>()..loadFamilyData(),
                      child: FamilyView(
                        openVotingTab: openVotingTab,
                        votingRequestId: votingRequestId,
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
