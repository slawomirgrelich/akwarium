import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

const aquariumReminderChannel = AndroidNotificationChannel(
  'aquarium_tasks',
  'Zadania akwarystyczne',
  description: 'Przypomnienia o zadaniach akwarium',
  importance: Importance.high,
);

AndroidScheduleMode selectAndroidScheduleMode({required bool exactAllowed}) =>
    exactAllowed
    ? AndroidScheduleMode.exactAllowWhileIdle
    : AndroidScheduleMode.inexactAllowWhileIdle;

class NotificationDiagnostics {
  const NotificationDiagnostics({
    required this.initialized,
    required this.notificationsEnabled,
    required this.exactAlarmsEnabled,
    required this.timezone,
    required this.pendingCount,
  });

  final bool initialized;
  final bool notificationsEnabled;
  final bool exactAlarmsEnabled;
  final String timezone;
  final int pendingCount;
}

/// Platform adapter for reminders. Web intentionally falls back to in-app UI.
class LocalReminderService {
  LocalReminderService._();

  static final instance = LocalReminderService._();
  final _notifications = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  bool _notificationsEnabled = false;
  bool _exactAlarmsEnabled = false;
  String _timezoneName = tz.local.name;

  Future<void> initialize() async {
    if (kIsWeb) return;
    try {
      tz.initializeTimeZones();
      await _configureLocalTimezone().timeout(const Duration(seconds: 3));

      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
        macOS: DarwinInitializationSettings(),
        linux: LinuxInitializationSettings(defaultActionName: 'Otwórz'),
      );
      _ready =
          await _notifications
              .initialize(settings)
              .timeout(const Duration(seconds: 3)) ??
          false;
      if (!_ready) {
        debugPrint('Local notification plugin did not initialize.');
        return;
      }

      final android = _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await android?.createNotificationChannel(aquariumReminderChannel);

      final notificationPermission =
          await android
              ?.requestNotificationsPermission()
              .timeout(const Duration(seconds: 3));
      _notificationsEnabled = notificationPermission ?? true;
      _exactAlarmsEnabled =
          await android
              ?.canScheduleExactNotifications()
              .timeout(const Duration(seconds: 3)) ??
          false;

      await _notifications
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      await _notifications
          .resolvePlatformSpecificImplementation<
            MacOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);

      debugPrint(
        'Local reminders initialized: timezone=$_timezoneName, '
        'notifications=$_notificationsEnabled, '
        'exactAlarms=$_exactAlarmsEnabled.',
      );
    } on TimeoutException {
      _ready = false;
      debugPrint(
        'Local notification initialization timed out; the app will continue.',
      );
    } catch (error, stackTrace) {
      _ready = false;
      debugPrint('Local notification initialization failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> schedule(
    ScheduledReminder reminder, {
    bool ignoreReminderPreference = false,
  }) async {
    if (kIsWeb) return;
    if (!ignoreReminderPreference) {
      final preferences = await SharedPreferences.getInstance();
      if (preferences.getBool('notifications_reminders_enabled') == false) {
        debugPrint(
          'Skipped local reminder ${reminder.id}: task reminders disabled.',
        );
        return;
      }
    }
    if (!_ready) await initialize();
    if (!_ready) {
      debugPrint(
        'Could not schedule local reminder ${reminder.id}: '
        'plugin is unavailable.',
      );
      return;
    }
    if (!_notificationsEnabled) {
      debugPrint(
        'Could not schedule local reminder ${reminder.id}: '
        'notification permission is disabled.',
      );
      return;
    }

    final scheduledDate = tz.TZDateTime.from(reminder.date, tz.local);
    if (!scheduledDate.isAfter(tz.TZDateTime.now(tz.local))) {
      debugPrint(
        'Skipped local reminder ${reminder.id}: $scheduledDate is in '
        'the past in $_timezoneName.',
      );
      return;
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'aquarium_tasks',
        'Zadania akwarystyczne',
        channelDescription: 'Przypomnienia o zadaniach akwarium',
        importance: Importance.high,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
      ),
      iOS: DarwinNotificationDetails(),
      macOS: DarwinNotificationDetails(),
    );

    try {
      await _scheduleWithFallback(
        reminder: reminder,
        scheduledDate: scheduledDate,
        details: details,
      );
    } on Object catch (error, stackTrace) {
      debugPrint(
        'Failed to schedule local reminder ${reminder.id}: $error',
      );
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> _scheduleWithFallback({
    required ScheduledReminder reminder,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails details,
  }) async {
    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final exactAllowed =
        await android?.canScheduleExactNotifications() ??
        _exactAlarmsEnabled;
    _exactAlarmsEnabled = exactAllowed;
    var mode = selectAndroidScheduleMode(exactAllowed: exactAllowed);

    try {
      await _notifications.zonedSchedule(
        reminder.id,
        reminder.title,
        reminder.body,
        scheduledDate,
        details,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        androidScheduleMode: mode,
      );
    } on Object catch (error, stackTrace) {
      debugPrint(
        'Exact reminder scheduling failed for ${reminder.id}; '
        'retrying without exact alarm: $error',
      );
      debugPrintStack(stackTrace: stackTrace);
      if (mode == AndroidScheduleMode.exactAllowWhileIdle) {
        mode = AndroidScheduleMode.inexactAllowWhileIdle;
        await _notifications.zonedSchedule(
          reminder.id,
          reminder.title,
          reminder.body,
          scheduledDate,
          details,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          androidScheduleMode: mode,
        );
      }
    }

    debugPrint(
      'Scheduled reminder ${reminder.id} for $scheduledDate '
      '($mode, timezone=$_timezoneName).',
    );
  }

  Future<void> cancel(int id) async {
    if (kIsWeb) return;
    if (!_ready) return;
    try {
      await _notifications.cancel(id);
    } catch (error, stackTrace) {
      debugPrint('Failed to cancel local reminder $id: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> cancelAll() async {
    if (kIsWeb || !_ready) return;
    await _notifications.cancelAll();
  }

  Future<bool> taskRemindersEnabled() async {
    if (kIsWeb) return false;
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool('notifications_reminders_enabled') ?? true;
  }

  Future<bool> requestExactAlarmsPermission() async {
    if (kIsWeb || !_ready) return false;
    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return true;
    await android.requestExactAlarmsPermission();
    _exactAlarmsEnabled =
        await android.canScheduleExactNotifications() ?? false;
    return _exactAlarmsEnabled;
  }

  Future<NotificationDiagnostics> diagnostics() async {
    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      _notificationsEnabled =
          await android.areNotificationsEnabled() ?? _notificationsEnabled;
      _exactAlarmsEnabled =
          await android.canScheduleExactNotifications() ??
          _exactAlarmsEnabled;
    }
    final pending = _ready
        ? await _notifications.pendingNotificationRequests()
        : const <PendingNotificationRequest>[];
    return NotificationDiagnostics(
      initialized: _ready,
      notificationsEnabled: _notificationsEnabled,
      exactAlarmsEnabled: _exactAlarmsEnabled,
      timezone: _timezoneName,
      pendingCount: pending.length,
    );
  }

  Future<void> scheduleTest() => schedule(
    ScheduledReminder(
      id: 2147000001,
      title: 'Akwarysta PRO',
      body: 'Test powiadomienia działa poprawnie.',
      date: DateTime.now().add(const Duration(seconds: 8)),
    ),
    ignoreReminderPreference: true,
  );

  Future<void> _configureLocalTimezone() async {
    try {
      final timezone = await FlutterTimezone.getLocalTimezone();
      _timezoneName = timezone.identifier;
      tz.setLocalLocation(tz.getLocation(_timezoneName));
    } catch (error, stackTrace) {
      debugPrint(
        'Could not read the device timezone. Keeping ${tz.local.name}: '
        '$error',
      );
      debugPrintStack(stackTrace: stackTrace);
      _timezoneName = tz.local.name;
    }
  }
}

class ScheduledReminder {
  const ScheduledReminder({
    required this.id,
    required this.title,
    required this.body,
    required this.date,
  });

  final int id;
  final String title;
  final String body;
  final DateTime date;
}
