import 'package:tadbirrah/core/routing/app_router.dart';
import 'package:tadbirrah/core/routing/app_routes.dart';
import 'package:tadbirrah/core/services/get_it_service.dart';
import 'package:tadbirrah/features/home/data/repos/home_repo.dart';

class NotificationNavigationHandler {
  NotificationNavigationHandler._();

  static Future<void> handlePayload(String? payload) async {
    if (payload == null || payload.isEmpty) return;

    // 1. لو الإشعار بيودّي على المطبخ
    if (payload == 'kitchen') {
      AppRouter.router.go(AppRoutes.kitchen);
      return;
    }

    // 2. لو الإشعار بيودّي على وصفة محددة: 'recipe:<id>'
    if (payload.startsWith('recipe:')) {
      final recipeId = payload.substring('recipe:'.length);
      final result = await getIt<HomeRepo>().getAllRecipesWithIngredients();
      result.fold((_) {}, (recipes) {
        final match = recipes.where((r) => r.id == recipeId).firstOrNull;
        if (match != null) {
          AppRouter.router.push(AppRoutes.recipeDetails, extra: match);
        }
      });
    }
  }
}
