import 'package:flutter/foundation.dart';
import 'package:tadbirrah/core/cache/cache_helper.dart';
import 'package:tadbirrah/core/services/local_notification_service.dart';
import 'package:tadbirrah/core/shared/household/data/models/household_model.dart';
import 'package:tadbirrah/features/home/data/models/recipe_model.dart';
import 'package:tadbirrah/features/home/data/models/recommended_recipe_model.dart';
import 'package:tadbirrah/features/home/data/services/recipe_recommendation_engine.dart';
import 'package:tadbirrah/features/kitchen/data/models/pantry_item_model.dart';

class ExpiryRescueAlert {
  const ExpiryRescueAlert({
    required this.item,
    this.rescueRecipe,
  });

  final PantryItemModel item;
  final RecommendedRecipeModel? rescueRecipe;
}

class NotificationCenterSnapshot {
  const NotificationCenterSnapshot({
    required this.notificationsEnabled,
    required this.reminderTime,
    required this.expiryAlerts,
    this.todayTopPick,
    this.cookedTodayRecipeName,
    this.leftoverExpiringTodayItems = const [],
  });

  const NotificationCenterSnapshot.empty()
      : notificationsEnabled = true,
        reminderTime = '11:00:00',
        expiryAlerts = const [],
        todayTopPick = null,
        cookedTodayRecipeName = null,
        leftoverExpiringTodayItems = const [];

  final bool notificationsEnabled;
  final String reminderTime;
  final List<ExpiryRescueAlert> expiryAlerts;
  final RecommendedRecipeModel? todayTopPick;
  final String? cookedTodayRecipeName;
  final List<PantryItemModel> leftoverExpiringTodayItems;

  NotificationCenterSnapshot copyWith({
    bool? notificationsEnabled,
    String? reminderTime,
    List<ExpiryRescueAlert>? expiryAlerts,
    RecommendedRecipeModel? todayTopPick,
    bool clearTodayTopPick = false,
    String? cookedTodayRecipeName,
    List<PantryItemModel>? leftoverExpiringTodayItems,
  }) {
    return NotificationCenterSnapshot(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
      expiryAlerts: expiryAlerts ?? this.expiryAlerts,
      todayTopPick:
          clearTodayTopPick ? null : (todayTopPick ?? this.todayTopPick),
      cookedTodayRecipeName:
          cookedTodayRecipeName ?? this.cookedTodayRecipeName,
      leftoverExpiringTodayItems:
          leftoverExpiringTodayItems ?? this.leftoverExpiringTodayItems,
    );
  }
}

class NotificationSchedulerService {
  NotificationSchedulerService({
    required LocalNotificationService localNotificationService,
    required RecipeRecommendationEngine recipeRecommendationEngine,
  })  : _localNotifications = localNotificationService,
        _engine = recipeRecommendationEngine;

  final LocalNotificationService _localNotifications;
  final RecipeRecommendationEngine _engine;

  /// Live snapshot powering NotificationsView across all tabs.
  final ValueNotifier<NotificationCenterSnapshot> snapshotNotifier =
      ValueNotifier<NotificationCenterSnapshot>(
    const NotificationCenterSnapshot.empty(),
  );

  /// Live count of active pantry alerts for the bell badge.
  final ValueNotifier<int> alertsCountNotifier = ValueNotifier<int>(0);

  static const int _dailyBaseId = 1000;
  static const int _expiryBaseId = 2000;
  static const int _daysToSchedule = 7;

  static const String _dismissedKeysPref = 'notif_dismissed_expiry_keys_v2';
  static const String _snoozedTodayDatePref = 'notif_snoozed_today_date_v1';
  static const String _snoozedTodayIdsPref = 'notif_snoozed_today_ids_v1';
  static const String _cookedTodayDatePref = 'notif_cooked_today_date_v1';
  static const String _cookedTodayNamePref = 'notif_cooked_today_name_v1';

  /// When true, the user explicitly edited their reminder time today, so we
  /// still fire today's reminder if the new time is still ahead of now.
  bool _allowTodayAfterCustomTime = false;

  // Last known sync inputs so manual dismiss/cooking can immediately reschedule.
  HouseholdModel? _lastHousehold;
  List<RecipeModel> _lastAllRecipes = const [];
  List<PantryItemModel> _lastPantryItems = const [];
  Set<String> _lastRecentMealIds = const {};

  String _todayIso() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  String _alertKey(PantryItemModel item) {
    final exp = item.expiryDate;
    final expStr = exp != null
        ? '${exp.year}-${exp.month.toString().padLeft(2, '0')}-${exp.day.toString().padLeft(2, '0')}'
        : 'none';
    return '${item.id}_$expStr';
  }

  Set<String> _getDismissedKeys() {
    return (CacheHelper.getStringList(key: _dismissedKeysPref) ?? const [])
        .toSet();
  }

  Future<void> _saveDismissedKeys(Set<String> keys) async {
    await CacheHelper.saveData(
      key: _dismissedKeysPref,
      value: keys.toList(),
    );
  }

  Set<String> _getSnoozedTodayItemIds() {
    final savedDate = CacheHelper.getString(key: _snoozedTodayDatePref);
    if (savedDate == _todayIso()) {
      return (CacheHelper.getStringList(key: _snoozedTodayIdsPref) ?? const [])
          .toSet();
    }
    return {};
  }

  Future<void> _saveSnoozedTodayItemIds(Set<String> itemIds) async {
    await CacheHelper.saveData(key: _snoozedTodayDatePref, value: _todayIso());
    await CacheHelper.saveData(
      key: _snoozedTodayIdsPref,
      value: itemIds.toList(),
    );
  }

  String? _getCookedTodayName() {
    final savedDate = CacheHelper.getString(key: _cookedTodayDatePref);
    if (savedDate == _todayIso()) {
      return CacheHelper.getString(key: _cookedTodayNamePref);
    }
    return null;
  }

  /// Called when the user finishes cooking or logs a meal today:
  /// - Snoozes expiry alerts for ingredients used in [recipe] for TODAY only
  ///   (so if leftovers still remain tomorrow, tomorrow suggests a fresh rescue meal!)
  /// - Marks today's lunch as cooked so today's reminder & top pick stop nagging
  Future<void> markRecipeCooked(RecipeModel recipe) async {
    final usedIngredientIds =
        recipe.ingredients.map((i) => i.ingredientId).toSet();

    final snoozedToday = _getSnoozedTodayItemIds();
    for (final alert in snapshotNotifier.value.expiryAlerts) {
      final ingId = alert.item.ingredientId;
      if (ingId != null && usedIngredientIds.contains(ingId)) {
        snoozedToday.add(alert.item.id);
      }
    }
    await _saveSnoozedTodayItemIds(snoozedToday);

    _allowTodayAfterCustomTime = false;
    await CacheHelper.saveData(key: _cookedTodayDatePref, value: _todayIso());
    await CacheHelper.saveData(key: _cookedTodayNamePref, value: recipe.nameAr);

    final remainingAlerts = snapshotNotifier.value.expiryAlerts
        .where((a) => !snoozedToday.contains(a.item.id))
        .toList();
    final leftoverItems = _lastPantryItems
        .where((item) =>
            snoozedToday.contains(item.id) &&
            item.expiryDate != null &&
            item.quantity > 0 &&
            item.isExpiringSoon(thresholdDays: 3))
        .toList();

    snapshotNotifier.value = snapshotNotifier.value.copyWith(
      expiryAlerts: remainingAlerts,
      clearTodayTopPick: true,
      cookedTodayRecipeName: recipe.nameAr,
      leftoverExpiringTodayItems: leftoverItems,
    );
    alertsCountNotifier.value = remainingAlerts.length;
  }

  /// Called when the user explicitly changes their reminder time so today's
  /// reminder still triggers if the newly chosen time is in the future today.
  void allowReminderToday() {
    _allowTodayAfterCustomTime = true;
  }

  /// Dismisses a single expiry alert from NotificationsView & cancels its OS alerts.
  Future<void> dismissExpiryAlert(PantryItemModel item) async {
    final dismissed = _getDismissedKeys()..add(_alertKey(item));
    await _saveDismissedKeys(dismissed);

    final remaining = snapshotNotifier.value.expiryAlerts
        .where((a) => _alertKey(a.item) != _alertKey(item))
        .toList();

    snapshotNotifier.value = snapshotNotifier.value.copyWith(
      expiryAlerts: remaining,
    );
    alertsCountNotifier.value = remaining.length;

    await _resyncIfReady();
  }

  /// Dismisses all currently visible expiry alerts.
  Future<void> dismissAllExpiryAlerts() async {
    final dismissed = _getDismissedKeys();
    for (final alert in snapshotNotifier.value.expiryAlerts) {
      dismissed.add(_alertKey(alert.item));
    }
    await _saveDismissedKeys(dismissed);

    snapshotNotifier.value = snapshotNotifier.value.copyWith(
      expiryAlerts: const [],
    );
    alertsCountNotifier.value = 0;

    await _resyncIfReady();
  }

  Future<void> _resyncIfReady() async {
    final household = _lastHousehold;
    if (household == null || _lastAllRecipes.isEmpty) return;
    await syncAll(
      household: household,
      allRecipes: _lastAllRecipes,
      pantryItems: _lastPantryItems,
      recentMealLogRecipeIds: _lastRecentMealIds,
    );
  }

  /// بتعيد حساب وجدولة كل الإشعارات الديناميكية بناءً على آخر حالة للبيت والمطبخ
  Future<void> syncAll({
    required HouseholdModel household,
    required List<RecipeModel> allRecipes,
    required List<PantryItemModel> pantryItems,
    required Set<String> recentMealLogRecipeIds,
  }) async {
    _lastHousehold = household;
    _lastAllRecipes = allRecipes;
    _lastPantryItems = pantryItems;
    _lastRecentMealIds = recentMealLogRecipeIds;

    final dismissedKeys = _getDismissedKeys();
    final snoozedTodayIds = _getSnoozedTodayItemIds();
    final cookedTodayName = _getCookedTodayName();

    // 1. نحسب أفضل الوصفات وتنبيهات الصلاحية الحية لمركز الإشعارات (حتى لو الإشعارات مقفولة)
    final recommended = _engine.recommend(
      allRecipes: allRecipes,
      household: household,
      pantryItems: pantryItems,
      recentMealLogRecipeIds: recentMealLogRecipeIds,
    );

    final nonRecentRecommended = recommended
        .where((r) => !recentMealLogRecipeIds.contains(r.recipe.id))
        .toList();
    final freshPool =
        nonRecentRecommended.isNotEmpty ? nonRecentRecommended : recommended;

    final urgentItems = pantryItems
        .where((item) =>
            item.expiryDate != null &&
            item.quantity > 0 &&
            (item.isExpired || item.isExpiringSoon(thresholdDays: 3)) &&
            !dismissedKeys.contains(_alertKey(item)) &&
            !snoozedTodayIds.contains(item.id))
        .toList()
      ..sort((a, b) => a.expiryDate!.compareTo(b.expiryDate!));

    final nonRecentRecipes = allRecipes
        .where((r) => !recentMealLogRecipeIds.contains(r.id))
        .toList();
    final rescueRecipePool =
        nonRecentRecipes.isNotEmpty ? nonRecentRecipes : allRecipes;

    final expiryAlerts = urgentItems.map((item) {
      final rescue = (!item.isExpired && item.ingredientId != null)
          ? _engine.findBestRescueRecipeForIngredient(
              ingredientId: item.ingredientId!,
              allRecipes: rescueRecipePool,
              household: household,
              pantryItems: pantryItems,
              recentMealLogRecipeIds: recentMealLogRecipeIds,
            )
          : null;
      return ExpiryRescueAlert(item: item, rescueRecipe: rescue);
    }).toList();

    final leftoverExpiringTodayItems = pantryItems
        .where((item) =>
            snoozedTodayIds.contains(item.id) &&
            item.expiryDate != null &&
            item.quantity > 0 &&
            item.isExpiringSoon(thresholdDays: 3) &&
            !dismissedKeys.contains(_alertKey(item)))
        .toList()
      ..sort((a, b) => a.expiryDate!.compareTo(b.expiryDate!));

    snapshotNotifier.value = NotificationCenterSnapshot(
      notificationsEnabled: household.notificationsEnabled,
      reminderTime: household.reminderTime,
      expiryAlerts: expiryAlerts,
      todayTopPick: cookedTodayName != null
          ? null
          : (freshPool.isNotEmpty ? freshPool.first : null),
      cookedTodayRecipeName: cookedTodayName,
      leftoverExpiringTodayItems: leftoverExpiringTodayItems,
    );
    alertsCountNotifier.value = expiryAlerts.length;

    // 2. لو المستخدم قافل الإشعارات، نلغي كل المجدول ونقف
    if (!household.notificationsEnabled) {
      await _localNotifications.cancelAll();
      return;
    }

    // 3. نمسح الجدول القديم عشان ميبقاش فيه إشعارات لمكونات اتمسحت أو وقت قديم
    await _localNotifications.cancelAll();

    // 4. نجدول تذكير الغدا للـ 7 أيام الجاية (لو طبخ النهارده وما غيّرش الوقت نبدأ من بكرة)
    await _scheduleDailyLunchReminders(
      household: household,
      recommended: freshPool,
      cookedToday: cookedTodayName != null && !_allowTodayAfterCustomTime,
    );

    // 5. نجدول تنبيهات إنقاذ المكونات اللي ليها تاريخ صلاحية ولسه متعالجتش
    await _schedulePantryExpiryAlerts(
      household: household,
      allRecipes: rescueRecipePool,
      pantryItems: pantryItems,
      recentMealLogRecipeIds: recentMealLogRecipeIds,
      dismissedKeys: dismissedKeys,
    );
  }

  /// إلغاء كل الإشعارات وتصفير مركز الإشعارات (مثلاً عند تسجيل الخروج)
  Future<void> clearAll() async {
    _lastHousehold = null;
    _lastAllRecipes = const [];
    _lastPantryItems = const [];
    _lastRecentMealIds = const {};
    alertsCountNotifier.value = 0;
    snapshotNotifier.value = const NotificationCenterSnapshot.empty();
    await CacheHelper.removeData(key: _dismissedKeysPref);
    await CacheHelper.removeData(key: _snoozedTodayDatePref);
    await CacheHelper.removeData(key: _snoozedTodayIdsPref);
    await CacheHelper.removeData(key: _cookedTodayDatePref);
    await CacheHelper.removeData(key: _cookedTodayNamePref);
    await _localNotifications.cancelAll();
  }

  // جدولة إشعارات الغدا اليومية بناءً على أفضل الوصفات الموصى بها
  Future<void> _scheduleDailyLunchReminders({
    required HouseholdModel household,
    required List<RecommendedRecipeModel> recommended,
    required bool cookedToday,
  }) async {
    if (recommended.isEmpty) return;

    final (hour, minute) = _parseReminderTime(household.reminderTime);
    final now = DateTime.now();

    // لو طبخ النهارده أو معاد النهارده عدى بالفعل، نبدأ الجدولة من بكرة
    final todayAtReminder =
        DateTime(now.year, now.month, now.day, hour, minute);
    final startOffset = (!cookedToday && todayAtReminder.isAfter(now)) ? 0 : 1;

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
    required Set<String> dismissedKeys,
  }) async {
    // نجيب المكونات اللي لسه منتهتش وليها expiryDate ولسه متلغتش، ونرتبها بالأقرب للانتهاء
    final trackedItems = pantryItems
        .where((item) =>
            item.expiryDate != null &&
            item.quantity > 0 &&
            (item.daysUntilExpiry() ?? -1) >= 0 &&
            !dismissedKeys.contains(_alertKey(item)))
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
