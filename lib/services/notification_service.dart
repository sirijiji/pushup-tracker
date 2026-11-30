import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  /// Daily scheduling is implemented on Android and iOS/iPadOS only. Linux
  /// registers a notifier so initialization succeeds, but the plugin has no
  /// scheduling API there.
  bool get supportsReminders =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Initializes the plugin for the current platform. Never throws: a
  /// notification failure must not prevent the app from launching.
  Future<bool> init() async {
    if (_initialized) return true;
    try {
      tz.initializeTimeZones();
      await _setLocalLocation();
      await _plugin.initialize(settings: _settingsForPlatform());
      _initialized = true;
      return true;
    } catch (error, stack) {
      debugPrint('Notification initialization failed: $error\n$stack');
      return false;
    }
  }

  /// The timezone package defaults [tz.local] to UTC until a location is set.
  /// Resolve the device's IANA zone so a 18:00 reminder fires at 18:00 local.
  Future<void> _setLocalLocation() async {
    try {
      final timezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezone.identifier));
    } catch (error) {
      debugPrint('Could not resolve the local timezone: $error');
    }
  }

  InitializationSettings _settingsForPlatform() {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        );
      case TargetPlatform.iOS:
        return const InitializationSettings(
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        );
      case TargetPlatform.macOS:
        return const InitializationSettings(
          macOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        );
      case TargetPlatform.linux:
        return const InitializationSettings(
          linux: LinuxInitializationSettings(defaultActionName: 'Open'),
        );
      case TargetPlatform.windows:
      case TargetPlatform.fuchsia:
        return const InitializationSettings();
    }
  }

  /// Requests the platform notification permission. Returns true when the app
  /// may post notifications, including platforms that do not gate them.
  Future<bool> requestPermission() async {
    if (!supportsReminders) return false;
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        return await android?.requestNotificationsPermission() ?? true;
      }
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      return await ios?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    } catch (error) {
      debugPrint('Notification permission request failed: $error');
      return false;
    }
  }

  /// Schedules the daily reminder. Returns false when the platform does not
  /// support it, permission is denied, or the plugin fails.
  Future<bool> scheduleDailyReminder(int hour, int minute) async {
    if (!supportsReminders) return false;
    if (!await init()) return false;
    final granted = await requestPermission();
    if (!granted) return false;
    try {
      await _plugin.zonedSchedule(
        id: 0,
        title: 'Push-up Time!',
        body: 'Time to crush your daily push-up goal. Let\'s go!',
        scheduledDate: _nextInstanceOfTime(hour, minute),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'pushup_reminder',
            'Daily Push-up Reminder',
            channelDescription: 'Reminds you to do your daily push-ups',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      return true;
    } catch (error) {
      debugPrint('Could not schedule daily reminder: $error');
      return false;
    }
  }

  Future<void> cancelReminder() async {
    if (!supportsReminders) return;
    if (!await init()) return;
    try {
      await _plugin.cancel(id: 0);
    } catch (error) {
      debugPrint('Could not cancel daily reminder: $error');
    }
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
