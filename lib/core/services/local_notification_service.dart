import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class LocalNotificationService {
  // Init
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  // Callback  when a notification is tapped (Will be linked with GoRouter)
  void Function(String? payload)? onNotificationTap;

  // Channels (Android)
  static const AndroidNotificationChannel _dailyChannel =
      AndroidNotificationChannel(
    'tadbirrah_daily_lunch', // id
    'تذكير الغداء اليومي', // title
    description: 'اقتراح يومي للغداء حسب مطبخك وميزانيتك', // description
    importance: Importance.high,
  );

  static const AndroidNotificationChannel _expiryChannel =
      AndroidNotificationChannel(
    'tadbirrah_pantry_expiry',
    'تنبيهات صلاحية المطبخ',
    description: 'تنبيه قبل انتهاء صلاحية مكوناتك مع اقتراح وصفة لإنقاذها',
    importance: Importance.high,
  );

  // Initialize the notification service
  Future<void> init() async {
    if (_isInitialized) return;

    // The local tiimezone of the device is used to schedule notifications at the correct local time.
    tz.initializeTimeZones();
    try {
      final tzInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(tzInfo.identifier));
    } catch (e) {
      debugPrint('Timezone fallback to UTC: $e');
    }

    // Android & iOS initialization settings
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false, // هنطلب الإذن وقت ما نحتاجه
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        onNotificationTap?.call(response.payload);
      },
    );

    // Create notification channels for Android
    final androidPlugin =
        _flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(_dailyChannel);
    await androidPlugin?.createNotificationChannel(_expiryChannel);

    _isInitialized = true;
  }

  Future<bool> requestPermissions() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final androidPlugin = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      return await androidPlugin?.requestNotificationsPermission() ?? true;
    }

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final iosPlugin = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>();
      return await iosPlugin?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }

    return true;
  }

  /// 3. If the app opened from a notification while terminated
  Future<String?> getInitialPayload() async {
    final details = await _flutterLocalNotificationsPlugin
        .getNotificationAppLaunchDetails();
    if (details != null && details.didNotificationLaunchApp) {
      return details.notificationResponse?.payload;
    }
    return null;
  }

  /// 4. Show an instant notification (useful for testing and displaying FCM notifications in phase 2)
  Future<void> showInstant({
    required int id,
    required String title,
    required String body,
    String? payload,
    bool isExpiryChannel = false,
  }) async {
    await _flutterLocalNotificationsPlugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails:
          _buildDetails(isExpiryChannel: isExpiryChannel, body: body),
      payload: payload,
    );
  }

  /// 5. Schedule a notification at a specific time (e.g., daily lunch reminder)
  Future<void> scheduleAt({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
    bool isExpiryChannel = false,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    final tzDate = tz.TZDateTime.from(scheduledDate, tz.local);

    // Don't schedule notifications in the past
    if (!tzDate.isAfter(now)) return;

    var scheduleMode = AndroidScheduleMode.inexactAllowWhileIdle;
    if (defaultTargetPlatform == TargetPlatform.android) {
      final androidPlugin = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      final canExact =
          await androidPlugin?.canScheduleExactNotifications() ?? false;
      if (canExact) {
        scheduleMode = AndroidScheduleMode.exactAllowWhileIdle;
      }
    }

    await _flutterLocalNotificationsPlugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tzDate,
      notificationDetails:
          _buildDetails(isExpiryChannel: isExpiryChannel, body: body),
      androidScheduleMode: scheduleMode,
      payload: payload,
    );

    debugPrint(
      '[Notifications] Scheduled #$id at $tzDate (now: $now, mode: ${scheduleMode.name})',
    );
  }

  Future<void> cancel(int id) =>
      _flutterLocalNotificationsPlugin.cancel(id: id);

  Future<void> cancelAll() => _flutterLocalNotificationsPlugin.cancelAll();

  NotificationDetails _buildDetails({
    required bool isExpiryChannel,
    required String body,
  }) {
    final channel = isExpiryChannel ? _expiryChannel : _dailyChannel;
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channel.id,
        channel.name,
        channelDescription: channel.description,
        importance: channel.importance,
        priority: Priority.high,
        styleInformation: BigTextStyleInformation(body),
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }
}
