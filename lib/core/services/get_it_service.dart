import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tadbirrah/core/cache/cache_helper.dart';
import 'package:tadbirrah/core/database/app_database.dart';
import 'package:tadbirrah/core/services/connectivity_service.dart';
import 'package:tadbirrah/core/services/household_setup_service.dart';
import 'package:tadbirrah/core/services/sync_service.dart';
import 'package:tadbirrah/core/theme/theme_cubit.dart';
import 'package:tadbirrah/features/auth/data/repos/auth_repo.dart';
import 'package:tadbirrah/features/auth/data/repos/auth_repo_impl.dart';
import 'package:tadbirrah/features/auth/presentation/manager/cubit/auth_cubit.dart';
import 'package:tadbirrah/core/shared/household/cubit/household_cubit.dart';
import 'package:tadbirrah/core/shared/household/data/repos/household_repo.dart';
import 'package:tadbirrah/core/shared/household/data/repos/household_repo_impl.dart';
import 'package:tadbirrah/features/household_setup/presentation/manager/cubit/household_setup_cubit.dart';
import 'package:tadbirrah/features/family/presentation/manager/cubit/family_cubit.dart';
import 'package:tadbirrah/features/favorites/data/repos/favorites_repo.dart';
import 'package:tadbirrah/features/favorites/data/repos/favorites_repo_impl.dart';
import 'package:tadbirrah/features/favorites/presentation/manager/cubit/favorites_cubit.dart';
import 'package:tadbirrah/features/home/data/repos/home_repo.dart';
import 'package:tadbirrah/features/home/data/repos/home_repo_impl.dart';
import 'package:tadbirrah/features/home/data/services/recipe_recommendation_engine.dart';
import 'package:tadbirrah/features/home/presentation/manager/cubit/home_cubit.dart';
import 'package:tadbirrah/features/kitchen/data/repos/kitchen_repo.dart';
import 'package:tadbirrah/features/kitchen/data/repos/kitchen_repo_impl.dart';
import 'package:tadbirrah/features/kitchen/presentation/manager/cubit/kitchen_cubit.dart';
import 'package:tadbirrah/features/recipe_details/data/repos/recipe_details_repo.dart';
import 'package:tadbirrah/features/recipe_details/data/repos/recipe_details_repo_impl.dart';
import 'package:tadbirrah/features/recipe_details/presentation/manager/cubit/recipe_details_cubit.dart';
import 'package:tadbirrah/features/cooking_mode/presentation/manager/cubit/cooking_mode_cubit.dart';
import 'package:tadbirrah/features/meal_history/data/repos/meal_history_repo.dart';
import 'package:tadbirrah/features/meal_history/data/repos/meal_history_repo_impl.dart';
import 'package:tadbirrah/features/meal_history/presentation/manager/cubit/meal_history_cubit.dart';
import 'package:tadbirrah/features/shopping_list/data/repos/shopping_repo.dart';
import 'package:tadbirrah/features/shopping_list/data/repos/shopping_repo_impl.dart';
import 'package:tadbirrah/features/shopping_list/presentation/manager/cubit/shopping_cubit.dart';

import '../api/api_consumer.dart';
import '../api/api_endpoints.dart';
import '../api/dio_consumer.dart';
import '../api/dio_interceptor.dart';
import '../cache/secure_cache_helper.dart';
import 'logged_in_service.dart';
import 'onboarding_service.dart';

final getIt = GetIt.instance;

Future<void> setupGetIt() async {
  // Storage
  getIt.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );

  getIt.registerLazySingleton<SecureCacheHelper>(
    () => SecureCacheHelper(secureStorage: getIt<FlutterSecureStorage>()),
  );

  getIt.registerLazySingleton<CacheHelper>(
    () => CacheHelper(),
  );

  // Themes
  getIt.registerFactory<ThemeCubit>(() => ThemeCubit());

  // Services
  getIt.registerLazySingleton<LoggedInService>(
    () => LoggedInService(supabaseClient: getIt<SupabaseClient>()),
  );

  getIt.registerLazySingleton<OnboardingService>(
    () => OnboardingService(cacheHelper: getIt<CacheHelper>()),
  );

  getIt.registerLazySingleton<HouseholdSetupService>(
    () => HouseholdSetupService(),
  );

  // Database & Offline Sync
  getIt.registerLazySingleton<AppDatabase>(() => AppDatabase());

  getIt.registerLazySingleton<ConnectivityService>(
    () => ConnectivityService(),
  );

  getIt.registerLazySingleton<SyncService>(
    () => SyncService(
      appDatabase: getIt<AppDatabase>(),
      supabaseClient: getIt<SupabaseClient>(),
      connectivityService: getIt<ConnectivityService>(),
    ),
  );

  // Dio & Interceptors
  getIt.registerLazySingleton<DioInterceptor>(
    () => DioInterceptor(secureCacheHelper: getIt<SecureCacheHelper>()),
  );

  getIt.registerLazySingleton<PrettyDioLogger>(
    () => PrettyDioLogger(
      requestHeader: true,
      requestBody: true,
      responseBody: true,
      responseHeader: false,
      error: true,
      compact: true,
    ),
  );

  getIt.registerLazySingleton<Dio>(() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.supabaseUrl,
        connectTimeout: ApiEndpoints.connectTimeout,
        receiveTimeout: ApiEndpoints.receiveTimeout,
        sendTimeout: ApiEndpoints.sendTimeout,
      ),
    );

    dio.interceptors.addAll([
      getIt<DioInterceptor>(),
      getIt<PrettyDioLogger>(),
    ]);

    return dio;
  });

  // API Consumer
  getIt.registerLazySingleton<ApiConsumer>(
    () => DioConsumer(dio: getIt<Dio>()),
  );

  // Supabase Instance to be used across the app for authentication and database operations
  getIt.registerLazySingleton<SupabaseClient>(() => Supabase.instance.client);

  // Authentication
  getIt.registerLazySingleton<AuthRepo>(
    () => AuthRepoImpl(
      supabaseClient: getIt<SupabaseClient>(),
      householdSetupService: getIt<HouseholdSetupService>(),
      appDatabase: getIt<AppDatabase>(),
      shoppingRepo: getIt<ShoppingRepo>(),
    ),
  );

  getIt.registerFactory<AuthCubit>(
    () => AuthCubit(getIt<AuthRepo>()),
  );

  // Shared Household
  getIt.registerLazySingleton<HouseholdRepo>(
    () => HouseholdRepoImpl(
        supabaseClient: getIt<SupabaseClient>(),
        appDatabase: getIt<AppDatabase>()),
  );

  getIt.registerFactory<HouseholdCubit>(
    () => HouseholdCubit(householdRepo: getIt<HouseholdRepo>()),
  );

  // Household Setup
  getIt.registerFactory<HouseholdSetupCubit>(
    () => HouseholdSetupCubit(
      householdSetupService: getIt<HouseholdSetupService>(),
      householdRepo: getIt<HouseholdRepo>(),
    ),
  );

  // Kitchen
  getIt.registerLazySingleton<KitchenRepo>(
    () => KitchenRepoImpl(
      supabaseClient: getIt<SupabaseClient>(),
      appDatabase: getIt<AppDatabase>(),
      connectivityService: getIt<ConnectivityService>(),
      syncService: getIt<SyncService>(),
    ),
  );

  getIt.registerFactory<KitchenCubit>(
    () => KitchenCubit(
      kitchenRepo: getIt<KitchenRepo>(),
      householdRepo: getIt<HouseholdRepo>(),
    ),
  );

  // Favorites
  getIt.registerLazySingleton<FavoritesRepo>(
    () => FavoritesRepoImpl(
      supabaseClient: getIt<SupabaseClient>(),
      appDatabase: getIt<AppDatabase>(),
      connectivityService: getIt<ConnectivityService>(),
      syncService: getIt<SyncService>(),
    ),
  );

  getIt.registerFactory<FavoritesCubit>(
    () => FavoritesCubit(
      favoritesRepo: getIt<FavoritesRepo>(),
      kitchenRepo: getIt<KitchenRepo>(),
      householdRepo: getIt<HouseholdRepo>(),
      recommendationEngine: getIt<RecipeRecommendationEngine>(),
    ),
  );

  // Home
  getIt.registerLazySingleton<HomeRepo>(
    () => HomeRepoImpl(supabaseClient: getIt<SupabaseClient>()),
  );

  getIt.registerLazySingleton<RecipeRecommendationEngine>(
    () => RecipeRecommendationEngine(),
  );

  getIt.registerFactory<HomeCubit>(
    () => HomeCubit(
      homeRepo: getIt<HomeRepo>(),
      kitchenRepo: getIt<KitchenRepo>(),
      householdRepo: getIt<HouseholdRepo>(),
      favoritesRepo: getIt<FavoritesRepo>(),
      recipeDetailsRepo: getIt<RecipeDetailsRepo>(),
      recommendationEngine: getIt<RecipeRecommendationEngine>(),
    ),
  );

  // Family
  getIt.registerFactory<FamilyCubit>(
    () => FamilyCubit(
      householdRepo: getIt<HouseholdRepo>(),
      homeRepo: getIt<HomeRepo>(),
      kitchenRepo: getIt<KitchenRepo>(),
      recommendationEngine: getIt<RecipeRecommendationEngine>(),
      authRepo: getIt<AuthRepo>(),
    ),
  );

  // Recipe Details
  getIt.registerLazySingleton<RecipeDetailsRepo>(
    () => RecipeDetailsRepoImpl(supabaseClient: getIt<SupabaseClient>()),
  );

  getIt.registerFactory<RecipeDetailsCubit>(
    () => RecipeDetailsCubit(
      recipeDetailsRepo: getIt<RecipeDetailsRepo>(),
      householdRepo: getIt<HouseholdRepo>(),
      kitchenRepo: getIt<KitchenRepo>(),
      favoritesRepo: getIt<FavoritesRepo>(),
      shoppingRepo: getIt<ShoppingRepo>(),
    ),
  );

  // Shopping List
  getIt.registerLazySingleton<ShoppingRepo>(() => ShoppingRepoImpl());

  getIt.registerFactory<ShoppingCubit>(
    () => ShoppingCubit(
      shoppingRepo: getIt<ShoppingRepo>(),
      kitchenRepo: getIt<KitchenRepo>(),
    ),
  );

  // Meal History
  getIt.registerLazySingleton<MealHistoryRepo>(
    () => MealHistoryRepoImpl(supabaseClient: getIt<SupabaseClient>()),
  );

  getIt.registerFactory<MealHistoryCubit>(
    () => MealHistoryCubit(
      mealHistoryRepo: getIt<MealHistoryRepo>(),
      householdRepo: getIt<HouseholdRepo>(),
    ),
  );

  // Cooking Mode
  getIt.registerFactory<CookingModeCubit>(
    () => CookingModeCubit(recipeDetailsRepo: getIt<RecipeDetailsRepo>()),
  );
}
