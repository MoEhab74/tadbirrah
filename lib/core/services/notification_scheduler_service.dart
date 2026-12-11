import 'package:tadbirrah/core/services/local_notification_service.dart';
import 'package:tadbirrah/core/shared/household/data/models/household_model.dart';
import 'package:tadbirrah/features/home/data/models/recipe_model.dart';
import 'package:tadbirrah/features/home/data/models/recommended_recipe_model.dart';
import 'package:tadbirrah/features/home/data/services/recipe_recommendation_engine.dart';
import 'package:tadbirrah/features/kitchen/data/models/pantry_item_model.dart';

class NotificationSchedulerService {
  NotificationSchedulerService({
    required LocalNotificationService localNotificationService,
    required RecipeRecommendationEngine recipeRecommendationEngine,
  })  : _localNotifications = localNotificationService,
        _engine = recipeRecommendationEngine;

  final LocalNotificationService _localNotifications;
  final RecipeRecommendationEngine _engine;

  static const int _dailyBaseId = 1000;
  static const int _expiryBaseId = 2000;
  static const int _daysToSchedule = 7;

  /// بتعيد حساب وجدولة كل الإشعارات الديناميكية بناءً على آخر حالة للبيت والمطبخ
  Future<void> syncAll({
    required HouseholdModel household,
    required List<RecipeModel> allRecipes,
    required List<PantryItemModel> pantryItems,
    required Set<String> recentMealLogRecipeIds,
  }) async {
    // 1. لو المستخدم قافل الإشعارات، نلغي كل المجدول ونقف
    if (!household.notificationsEnabled) {
      await _localNotifications.cancelAll();
      return;
    }

    // 2. نمسح الجدول القديم عشان ميبقاش فيه إشعارات لمكونات اتمسحت أو وقت قديم
    await _localNotifications.cancelAll();

    // 3. نحسب أفضل الوصفات للبيت دلوقتي
    final recommended = _engine.recommend(
      allRecipes: allRecipes,
      household: household,
      pantryItems: pantryItems,
      recentMealLogRecipeIds: recentMealLogRecipeIds,
    );

    // 4. نجدول تذكير الغدا للـ 7 أيام الجاية (كل يوم وصفة مختلفة)
    await _scheduleDailyLunchReminders(
      household: household,
      recommended: recommended,
    );

    // 5. نجدول تنبيهات إنقاذ المكونات اللي ليها تاريخ صلاحية
    await _schedulePantryExpiryAlerts(
      household: household,
      allRecipes: allRecipes,
      pantryItems: pantryItems,
      recentMealLogRecipeIds: recentMealLogRecipeIds,
    );
  }

  /// إلغاء كل الإشعارات (مثلاً عند تسجيل الخروج)
  Future<void> clearAll() => _localNotifications.cancelAll();

  // جدولة إشعارات الغدا اليومية بناءً على أفضل الوصفات الموصى بها
  Future<void> _scheduleDailyLunchReminders({
    required HouseholdModel household,
    required List<RecommendedRecipeModel> recommended,
  }) async {
    if (recommended.isEmpty) return;

    final (hour, minute) = _parseReminderTime(household.reminderTime);
    final now = DateTime.now();

    // لو معاد النهارده عدى بالفعل، نبدأ الجدولة من بكرة
    final todayAtReminder =
        DateTime(now.year, now.month, now.day, hour, minute);
    final startOffset = todayAtReminder.isAfter(now) ? 0 : 1;

    final picks = recommended.take(_daysToSchedule).toList();

    for (var i = 0; i < picks.length; i++) {
      final rec = picks[i];
      final recipe = rec.recipe;
      final targetDate = DateTime(
        now.year,
        now.month,
        now.day + startOffset + i,
        hour,
        minute,
      );

      final title = 'اقتراح غدا النهارده: ${recipe.nameAr} 🍲';
      final body = _buildDailyBody(rec);

      await _localNotifications.scheduleAt(
        id: _dailyBaseId + i,
        title: title,
        body: body,
        scheduledDate: targetDate,
        payload: 'recipe:${recipe.id}',
      );
    }
  }

  String _buildDailyBody(RecommendedRecipeModel rec) {
    if (rec.rescuedIngredientNames.isNotEmpty) {
      final rescued = rec.rescuedIngredientNames.take(2).join(' و');
      return 'هتنقذ بيها $rescued قبل ما يبوظوا — وتجهز في ${rec.recipe.totalTimeMin} دقيقة!';
    }
    if (rec.missingCostEgp <= 0) {
      return 'كل مكوناتها في مطبخك وجاهزة للطبخ في ${rec.recipe.totalTimeMin} دقيقة!';
    }
    return '${rec.matchPercent}% من مكوناتها عندك، وناقصك حوالي ${rec.missingCostEgp} ج.م بس.';
  }

  // جدولة إشعارات إنقاذ المكونات اللي ليها تاريخ صلاحية
  Future<void> _schedulePantryExpiryAlerts({
    required HouseholdModel household,
    required List<RecipeModel> allRecipes,
    required List<PantryItemModel> pantryItems,
    required Set<String> recentMealLogRecipeIds,
  }) async {
    // نجيب المكونات اللي لسه منتهتش وليها expiryDate، ونرتبها بالأقرب للانتهاء
    final trackedItems = pantryItems
        .where((item) =>
            item.expiryDate != null &&
            item.quantity > 0 &&
            (item.daysUntilExpiry() ?? -1) >= 0)
        .toList()
      ..sort((a, b) => a.expiryDate!.compareTo(b.expiryDate!));

    var nextId = _expiryBaseId;

    // بحد أقصى 25 مكون (50 إشعار) عشان منعديش حدود نظام التشغيل (iOS آخره 64 إشعار مجدول)
    for (final item in trackedItems.take(25)) {
      final exp = item.expiryDate!;
      final rescue = item.ingredientId != null
          ? _engine.findBestRescueRecipeForIngredient(
              ingredientId: item.ingredientId!,
              allRecipes: allRecipes,
              household: household,
              pantryItems: pantryItems,
              recentMealLogRecipeIds: recentMealLogRecipeIds,
            )
          : null;

      final payload = rescue != null ? 'recipe:${rescue.recipe.id}' : 'kitchen';

      // تنبيه 1: قبل الانتهاء بيومين الساعة 10:00 صباحاً
      final twoDaysBefore = DateTime(exp.year, exp.month, exp.day - 2, 10, 0);
      await _localNotifications.scheduleAt(
        id: nextId++,
        title: 'الحق ${item.displayName} قبل ما يبوظ 🌿',
        body: rescue != null
            ? 'فاضله يومين — تقدر تعمل بيه «${rescue.recipe.nameAr}» وتنقذه!'
            : 'فاضله يومين في ${item.storageLocation} — افتح مطبخك قبل ما ينتهي.',
        scheduledDate: twoDaysBefore,
        payload: payload,
        isExpiryChannel: true,
      );

      // تنبيه 2: يوم الانتهاء الصبح الساعة 9:30 صباحاً
      final sameDayMorning = DateTime(exp.year, exp.month, exp.day, 9, 30);
      await _localNotifications.scheduleAt(
        id: nextId++,
        title: 'آخر يوم لـ ${item.displayName} ⏰',
        body: rescue != null
            ? 'صلاحيته بتنتهي النهارده — أنقذه بوصفة «${rescue.recipe.nameAr}»!'
            : 'صلاحيته بتنتهي النهارده في ${item.storageLocation} — راجع مطبخك.',
        scheduledDate: sameDayMorning,
        payload: payload,
        isExpiryChannel: true,
      );
    }
  }

  /// بتحوّل '11:00:00' أو '14:30' لـ (hour, minute)
  (int, int) _parseReminderTime(String raw) {
    final parts = raw.split(':');
    final hour = parts.isNotEmpty ? (int.tryParse(parts[0]) ?? 11) : 11;
    final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    return (hour.clamp(0, 23), minute.clamp(0, 59));
  }
}
