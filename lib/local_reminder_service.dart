import 'dart:async';
import 'dart:convert';

import 'package:app_settings/app_settings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'services/notification_deep_link.dart';

const aquariumReminderChannel = AndroidNotificationChannel(
  'aquarium_tasks',
  'Zadania akwarystyczne',
  description: 'Przypomnienia o zadaniach akwarium',
  importance: Importance.high,
);

/// Also the FCM default channel declared in AndroidManifest.xml.
const pushMessagesChannel = AndroidNotificationChannel(
  'akwarium_push',
  'Ogłoszenia i wiadomości',
  description: 'Powiadomienia wysyłane przez Akwarystę PRO',
  importance: Importance.high,
);

AndroidScheduleMode selectAndroidScheduleMode({required bool exactAllowed}) =>
    exactAllowed
    ? AndroidScheduleMode.exactAllowWhileIdle
    : AndroidScheduleMode.inexactAllowWhileIdle;

enum NotificationScheduleResult {
  scheduled,
  permissionDenied,
  disabled,
  pastDate,
  failed,
}

class NotificationReconciliationReport {
  const NotificationReconciliationReport({
    this.scheduled = 0,
    this.permissionDenied = 0,
    this.disabled = 0,
    this.pastDate = 0,
    this.failed = 0,
  });

  final int scheduled;
  final int permissionDenied;
  final int disabled;
  final int pastDate;
  final int failed;

  int get attempted =>
      scheduled + permissionDenied + disabled + pastDate + failed;

  bool get hasUnscheduled =>
      permissionDenied > 0 || disabled > 0 || pastDate > 0 || failed > 0;
}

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
  static const _desiredRemindersKey = 'local_reminder_desired_v1';
  final _notifications = FlutterLocalNotificationsPlugin();
  final Map<int, ScheduledReminder> _desiredReminders = {};
  Future<void>? _initializationFuture;
  Future<bool?>? _permissionRequest;
  bool _ready = false;
  bool _notificationsEnabled = false;
  bool _exactAlarmsEnabled = false;
  bool _timezoneReady = false;
  String _timezoneName = 'UTC';

  Future<void> initialize() {
    if (kIsWeb || _ready) return Future.value();
    return _initializationFuture ??= _initialize().whenComplete(() {
      _initializationFuture = null;
    });
  }

  Future<void> _initialize() async {
    try {
      tz.initializeTimeZones();
      await _configureLocalTimezone();
      await _loadDesiredReminders();

      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
        macOS: DarwinInitializationSettings(),
        linux: LinuxInitializationSettings(defaultActionName: 'Otwórz'),
      );
      _ready =
          await _notifications
              .initialize(
                settings,
                onDidReceiveNotificationResponse: (response) =>
                    NotificationDeepLinkController.instance.openPayload(
                      response.payload,
                    ),
              )
              .timeout(const Duration(seconds: 3)) ??
          false;
      if (!_ready) {
        debugPrint('Local notification plugin did not initialize.');
        return;
      }

      try {
        final launch = await _notifications
            .getNotificationAppLaunchDetails()
            .timeout(const Duration(seconds: 3));
        if (launch?.didNotificationLaunchApp ?? false) {
          NotificationDeepLinkController.instance.openPayload(
            launch!.notificationResponse?.payload,
          );
        }
      } on Object catch (error) {
        debugPrint('Could not read notification launch details: $error');
      }

      final android = _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      try {
        await android?.createNotificationChannel(aquariumReminderChannel);
        await android?.createNotificationChannel(pushMessagesChannel);
      } on Object catch (error, stackTrace) {
        debugPrint('Local notification channel creation failed: $error');
        debugPrintStack(stackTrace: stackTrace);
      }

      await _requestInitialPermissions();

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

  Future<NotificationScheduleResult> schedule(
    ScheduledReminder reminder, {
    bool ignoreReminderPreference = false,
  }) async {
    if (kIsWeb) return NotificationScheduleResult.failed;
    if (!ignoreReminderPreference) {
      await _rememberDesiredReminder(reminder);
    }
    try {
      if (!ignoreReminderPreference && !await taskRemindersEnabled()) {
        return NotificationScheduleResult.disabled;
      }

      await initialize();
      if (!_ready) return NotificationScheduleResult.failed;
      if (!await _refreshNotificationPermission()) {
        return NotificationScheduleResult.permissionDenied;
      }
      if (!_timezoneReady) {
        await _configureLocalTimezone();
      }

      final scheduledDate = tz.TZDateTime.from(reminder.date, tz.local);
      if (!scheduledDate.isAfter(tz.TZDateTime.now(tz.local))) {
        await _forgetDesiredReminder(reminder.id);
        debugPrint(
          'Skipped local reminder ${reminder.id}: $scheduledDate is in '
          'the past in $_timezoneName.',
        );
        return NotificationScheduleResult.pastDate;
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

      final scheduled = await _scheduleWithFallback(
        reminder: reminder,
        scheduledDate: scheduledDate,
        details: details,
      );
      return scheduled
          ? NotificationScheduleResult.scheduled
          : NotificationScheduleResult.failed;
    } on Object catch (error, stackTrace) {
      debugPrint(
        'Failed to schedule local reminder ${reminder.id}: $error',
      );
      debugPrintStack(stackTrace: stackTrace);
      return NotificationScheduleResult.failed;
    }
  }

  Future<NotificationReconciliationReport> reconcile() async {
    var scheduled = 0;
    var permissionDenied = 0;
    var disabled = 0;
    var pastDate = 0;
    var failed = 0;
    final reminders = _desiredReminders.values.toList(growable: false);
    for (final reminder in reminders) {
      switch (await schedule(reminder)) {
        case NotificationScheduleResult.scheduled:
          scheduled++;
        case NotificationScheduleResult.permissionDenied:
          permissionDenied++;
        case NotificationScheduleResult.disabled:
          disabled++;
        case NotificationScheduleResult.pastDate:
          pastDate++;
        case NotificationScheduleResult.failed:
          failed++;
      }
    }
    return NotificationReconciliationReport(
      scheduled: scheduled,
      permissionDenied: permissionDenied,
      disabled: disabled,
      pastDate: pastDate,
      failed: failed,
    );
  }

  Future<NotificationReconciliationReport> setTaskRemindersEnabled(
    bool enabled,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('notifications_reminders_enabled', enabled);
    if (!enabled) {
      final desiredCount = _desiredReminders.length;
      await cancelAll(preserveDesired: true);
      return NotificationReconciliationReport(disabled: desiredCount);
    }
    return reconcile();
  }

  Future<bool> _scheduleWithFallback({
    required ScheduledReminder reminder,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails details,
  }) async {
    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    var exactAllowed = _exactAlarmsEnabled;
    try {
      exactAllowed =
          await android?.canScheduleExactNotifications() ?? exactAllowed;
    } on Object catch (error, stackTrace) {
      debugPrint('Could not refresh exact alarm permission: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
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
        payload: reminder.payload,
      );
      debugPrint(
        'Scheduled reminder ${reminder.id} for $scheduledDate '
        '($mode, timezone=$_timezoneName).',
      );
      return true;
    } on Object catch (error, stackTrace) {
      debugPrint(
        'Exact reminder scheduling failed for ${reminder.id}; '
        'retrying without exact alarm: $error',
      );
      debugPrintStack(stackTrace: stackTrace);
      if (mode != AndroidScheduleMode.exactAllowWhileIdle) return false;
      mode = AndroidScheduleMode.inexactAllowWhileIdle;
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
          payload: reminder.payload,
        );
        debugPrint(
          'Scheduled reminder ${reminder.id} for $scheduledDate '
          '($mode, timezone=$_timezoneName).',
        );
        return true;
      } on Object catch (fallbackError, fallbackStackTrace) {
        debugPrint(
          'Fallback reminder scheduling failed for ${reminder.id}: '
          '$fallbackError',
        );
        debugPrintStack(stackTrace: fallbackStackTrace);
        return false;
      }
    }
  }

  Future<void> cancel(int id, {bool preserveDesired = false}) async {
    if (kIsWeb) return;
    if (!_ready) await initialize();
    if (!preserveDesired) await _forgetDesiredReminder(id);
    if (!_ready) return;
    try {
      await _notifications.cancel(id);
    } catch (error, stackTrace) {
      debugPrint('Failed to cancel local reminder $id: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> cancelAll({bool preserveDesired = false}) async {
    if (kIsWeb) return;
    if (!_ready) await initialize();
    if (!preserveDesired) {
      _desiredReminders.clear();
      await _persistDesiredReminders();
    }
    if (!_ready) return;
    try {
      await _notifications.cancelAll();
    } on Object catch (error, stackTrace) {
      debugPrint('Failed to cancel all local reminders: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<bool> taskRemindersEnabled() async {
    if (kIsWeb) return false;
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool('notifications_reminders_enabled') ?? true;
  }

  Future<bool> requestNotificationsPermission() async {
    if (kIsWeb) return false;
    await initialize();
    if (!_ready) return false;
    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return _notificationsEnabled;
    try {
      final requested = await android
          .requestNotificationsPermission()
          .timeout(const Duration(seconds: 8));
      final current = await android.areNotificationsEnabled();
      _notificationsEnabled = current ?? requested ?? false;
    } on Object catch (error, stackTrace) {
      debugPrint('Requesting notification permission failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      _notificationsEnabled = false;
    }
    return _notificationsEnabled;
  }

  /// Completes once the startup permission dialog, if any, has been answered.
  /// Initialization itself only waits for it for a few seconds.
  Future<void> get permissionPromptSettled async {
    await initialize();
    try {
      await _permissionRequest;
    } on Object catch (error) {
      debugPrint('Notification permission prompt failed: $error');
    }
  }

  /// Displays a push message received while the app is in the foreground.
  Future<void> showPushMessage({
    required int id,
    required String? title,
    required String? body,
  }) async {
    if (kIsWeb) return;
    await initialize();
    if (!_ready) return;
    try {
      await _notifications.show(
        id,
        title,
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            pushMessagesChannel.id,
            pushMessagesChannel.name,
            channelDescription: pushMessagesChannel.description,
            importance: Importance.high,
            priority: Priority.high,
            styleInformation: BigTextStyleInformation(body ?? ''),
          ),
        ),
      );
    } on Object catch (error, stackTrace) {
      debugPrint('Could not show push message: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<bool> requestExactAlarmsPermission() async {
    if (kIsWeb) return false;
    await initialize();
    if (!_ready) return false;
    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return true;
    try {
      await android.requestExactAlarmsPermission();
      _exactAlarmsEnabled =
          await android.canScheduleExactNotifications() ?? false;
    } on Object catch (error, stackTrace) {
      debugPrint('Requesting exact alarm permission failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
    return _exactAlarmsEnabled;
  }

  Future<bool> openNotificationSettings() async {
    if (kIsWeb) return false;
    try {
      await AppSettings.openAppSettings(
        type: AppSettingsType.notification,
      );
      return true;
    } on Object catch (error, stackTrace) {
      debugPrint('Could not open notification settings: $error');
      debugPrintStack(stackTrace: stackTrace);
      return false;
    }
  }

  Future<NotificationDiagnostics> diagnostics() async {
    if (!kIsWeb && !_ready) await initialize();
    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      try {
        _notificationsEnabled =
            await android.areNotificationsEnabled() ?? _notificationsEnabled;
        _exactAlarmsEnabled =
            await android.canScheduleExactNotifications() ??
            _exactAlarmsEnabled;
      } on Object catch (error, stackTrace) {
        debugPrint('Could not refresh notification diagnostics: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
    }
    var pending = const <PendingNotificationRequest>[];
    if (_ready) {
      try {
        pending = await _notifications.pendingNotificationRequests();
      } on Object catch (error, stackTrace) {
        debugPrint('Could not read pending notification requests: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
    }
    return NotificationDiagnostics(
      initialized: _ready,
      notificationsEnabled: _notificationsEnabled,
      exactAlarmsEnabled: _exactAlarmsEnabled,
      timezone: _timezoneName,
      pendingCount: pending.length,
    );
  }

  Future<NotificationScheduleResult> scheduleTest() => schedule(
    ScheduledReminder(
      id: 2147000001,
      title: 'Akwarysta PRO',
      body: 'Test powiadomienia działa poprawnie.',
      date: DateTime.now().add(const Duration(seconds: 8)),
    ),
    ignoreReminderPreference: true,
  );

  Future<void> _requestInitialPermissions() async {
    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    try {
      _permissionRequest = android?.requestNotificationsPermission();
      final requested = await _permissionRequest?.timeout(
        const Duration(seconds: 3),
      );
      final current = await android?.areNotificationsEnabled().timeout(
        const Duration(seconds: 3),
      );
      _notificationsEnabled = current ?? requested ?? true;
    } on Object catch (error, stackTrace) {
      debugPrint('Notification permission initialization failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      _notificationsEnabled = false;
    }

    if (android == null) {
      _exactAlarmsEnabled = true;
    } else {
      try {
        _exactAlarmsEnabled =
            await android
                .canScheduleExactNotifications()
                .timeout(const Duration(seconds: 3)) ??
            false;
      } on Object catch (error, stackTrace) {
        debugPrint('Exact alarm permission initialization failed: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
    }

    try {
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
    } on Object catch (error, stackTrace) {
      debugPrint('Apple notification permission request failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<bool> _refreshNotificationPermission() async {
    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return _notificationsEnabled;
    try {
      _notificationsEnabled =
          await android.areNotificationsEnabled() ?? _notificationsEnabled;
    } on Object catch (error, stackTrace) {
      debugPrint('Could not refresh notification permission: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
    return _notificationsEnabled;
  }

  Future<void> _configureLocalTimezone() async {
    try {
      final timezone = await FlutterTimezone.getLocalTimezone().timeout(
        const Duration(seconds: 3),
      );
      _timezoneName = timezone.identifier;
      tz.setLocalLocation(tz.getLocation(_timezoneName));
      _timezoneReady = true;
    } on TimeoutException catch (error) {
      debugPrint(
        'Reading the device timezone timed out. Keeping ${tz.local.name}: '
        '$error',
      );
      _timezoneName = tz.local.name;
      _timezoneReady = false;
    } on Object catch (error, stackTrace) {
      debugPrint(
        'Could not read the device timezone. Keeping ${tz.local.name}: '
        '$error',
      );
      debugPrintStack(stackTrace: stackTrace);
      _timezoneName = tz.local.name;
      _timezoneReady = false;
    }
  }

  Future<void> _rememberDesiredReminder(ScheduledReminder reminder) async {
    _desiredReminders[reminder.id] = reminder;
    await _persistDesiredReminders();
  }

  Future<void> _forgetDesiredReminder(int id) async {
    _desiredReminders.remove(id);
    await _persistDesiredReminders();
  }

  Future<void> _loadDesiredReminders() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final encoded = preferences.getStringList(_desiredRemindersKey) ?? const [];
      for (final value in encoded) {
        try {
          final reminder = ScheduledReminder.fromJson(
            Map<String, dynamic>.from(
              jsonDecode(value) as Map<String, dynamic>,
            ),
          );
          _desiredReminders.putIfAbsent(reminder.id, () => reminder);
        } on Object catch (error) {
          debugPrint('Could not restore a desired reminder: $error');
        }
      }
    } on Object catch (error, stackTrace) {
      debugPrint('Could not load desired local reminders: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> _persistDesiredReminders() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final encoded = _desiredReminders.values
          .map((reminder) => jsonEncode(reminder.toJson()))
          .toList(growable: false);
      await preferences.setStringList(_desiredRemindersKey, encoded);
    } on Object catch (error, stackTrace) {
      debugPrint('Could not persist desired local reminders: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}

class ScheduledReminder {
  const ScheduledReminder({
    required this.id,
    required this.title,
    required this.body,
    required this.date,
    this.payload,
  });

  final int id;
  final String title;
  final String body;
  final DateTime date;

  /// Deep link opened on tap (see `NotificationDeepLink`); optional so
  /// reminders persisted by older versions still load.
  final String? payload;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'date': date.toIso8601String(),
    if (payload != null) 'payload': payload,
  };

  factory ScheduledReminder.fromJson(Map<String, dynamic> json) =>
      ScheduledReminder(
        id: (json['id'] as num).toInt(),
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        date: DateTime.parse(json['date'] as String),
        payload: json['payload'] as String?,
      );
}
