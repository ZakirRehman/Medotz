import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:medots/core/database/app_database.dart';
import 'package:medots/core/error/app_logger.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

const String kDoseChannelId = 'medotz_daily_doses';
const String kRefillChannelId = 'medotz_refill_alerts';
const String kLiveChannelId = 'medotz_live_next_dose';

const String kMarkGivenActionId = 'MARK_GIVEN_ACTION';
const String kIosDoseCategoryId = 'DOSE_REMINDER_CATEGORY';

const int kRefillIdOffset = 500000;
const int kLiveNotificationId = 880001;

/// Background isolate entrypoint invoked when tapping notification actions.
@pragma('vm:entry-point')
Future<void> notificationTapBackground(NotificationResponse response) async {
  WidgetsFlutterBinding.ensureInitialized();

  if (response.actionId != kMarkGivenActionId || response.payload == null) {
    return;
  }

  final AppDatabase db = AppDatabase();
  try {
    final Map<String, dynamic> decoded =
        jsonDecode(response.payload!) as Map<String, dynamic>;
    final int? scheduleId = (decoded['scheduleId'] as num?)?.toInt();
    final String parentName = (decoded['parentName'] as String?) ?? 'Parent';
    if (scheduleId == null) {
      return;
    }

    final DoseToggleOutcome outcome = await db.toggleDoseGiven(
      scheduleId: scheduleId,
      forceGiven: true,
    );

    await NotificationService.instance.initialize(db: db, bindListeners: false);
    await NotificationService.instance.handleStockTransitionAlert(
      parentName: parentName,
      outcome: outcome,
    );
  } catch (error, stackTrace) {
    AppLogger.recordError(
      error,
      stackTrace,
      context: 'notification_tap_background',
    );
  } finally {
    await db.close();
  }
}

/// Offline local alarm, refill alert, and live pinned-card notification engine.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  AppDatabase? _db;
  bool _timezonesInitialized = false;
  bool _timezoneResolved = false;
  bool _isBackgroundIsolate = false;

  /// Ensures timezone tables are loaded and `tz.local` is resolved to the
  /// device's IANA location (never silently stuck on UTC when offset != 0).
  Future<tz.Location> ensureLocalTimezone({
    Future<String> Function()? getTimezoneIdentifier,
    Duration? deviceOffset,
  }) async {
    if (!_timezonesInitialized) {
      tz_data.initializeTimeZones();
      _timezonesInitialized = true;
    }

    final Duration localOffset = deviceOffset ?? DateTime.now().timeZoneOffset;

    if (_timezoneResolved &&
        getTimezoneIdentifier == null &&
        deviceOffset == null &&
        (tz.local.name != 'UTC' || localOffset == Duration.zero)) {
      return tz.local;
    }

    try {
      String? tzName;
      if (getTimezoneIdentifier != null) {
        tzName = await getTimezoneIdentifier();
      } else if (Platform.isAndroid || Platform.isIOS || Platform.isMacOS) {
        final TimezoneInfo tzInfo = await FlutterTimezone.getLocalTimezone()
            .timeout(const Duration(seconds: 2));
        tzName = tzInfo.identifier;
      }
      if (tzName != null &&
          tzName.trim().isNotEmpty &&
          (tzName.trim() != 'UTC' || localOffset == Duration.zero)) {
        final tz.Location location = tz.getLocation(tzName.trim());
        tz.setLocalLocation(location);
        _timezoneResolved = true;
        return location;
      }
    } catch (error, stackTrace) {
      AppLogger.recordError(
        error,
        stackTrace,
        context: 'timezone_init',
      );
    }

    final tz.Location fallback = _resolveOffsetFallbackLocation(localOffset);
    tz.setLocalLocation(fallback);
    _timezoneResolved = true;
    return fallback;
  }

  tz.Location _resolveOffsetFallbackLocation(Duration offset) {
    if (offset == const Duration(hours: 5)) {
      return tz.getLocation('Asia/Karachi');
    }

    tz.Location? matched;
    for (final tz.Location location in tz.timeZoneDatabase.locations.values) {
      if (location.name == 'UTC' && offset != Duration.zero) continue;
      if (location.currentTimeZone.offset == offset) {
        if (!location.name.startsWith('Etc/')) {
          return location;
        }
        matched ??= location;
      }
    }
    return matched ?? tz.getLocation('Asia/Karachi');
  }

  /// Explicitly requests Android & iOS notification permissions safely.
  Future<void> requestPermissions() async {
    if (Platform.isAndroid) {
      try {
        await _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
      } catch (error, stackTrace) {
        AppLogger.recordError(
          error,
          stackTrace,
          context: 'android_notification_permission',
        );
      }
    }

    if (Platform.isIOS) {
      try {
        await _plugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            );
      } catch (error, stackTrace) {
        AppLogger.recordError(
          error,
          stackTrace,
          context: 'ios_notification_permission',
        );
      }
    }
  }

  /// Initializes timezone tables, platform channels, and notification listeners.
  Future<void> initialize({
    required AppDatabase db,
    bool bindListeners = true,
  }) async {
    _db = db;
    _isBackgroundIsolate = !bindListeners;

    await ensureLocalTimezone();

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    final DarwinInitializationSettings darwinSettings =
        DarwinInitializationSettings(
      notificationCategories: <DarwinNotificationCategory>[
        DarwinNotificationCategory(
          kIosDoseCategoryId,
          actions: <DarwinNotificationAction>[
            DarwinNotificationAction.plain(
              kMarkGivenActionId,
              'Mark Given',
            ),
          ],
        ),
      ],
    );

    final InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    try {
      await _plugin.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: bindListeners
            ? (NotificationResponse response) {
                unawaited(_handleForegroundResponse(response));
              }
            : null,
        onDidReceiveBackgroundNotificationResponse:
            bindListeners ? notificationTapBackground : null,
      );
    } catch (error, stackTrace) {
      AppLogger.recordError(
        error,
        stackTrace,
        context: 'notification_initialize',
      );
    }

    if (bindListeners) {
      await requestPermissions();
    }
  }

  Future<void> _handleForegroundResponse(NotificationResponse response) async {
    if (response.actionId != kMarkGivenActionId || response.payload == null) {
      return;
    }
    final AppDatabase? db = _db;
    if (db == null) return;

    try {
      final Map<String, dynamic> decoded =
          jsonDecode(response.payload!) as Map<String, dynamic>;
      final int? scheduleId = (decoded['scheduleId'] as num?)?.toInt();
      final String parentName = (decoded['parentName'] as String?) ?? 'Parent';
      if (scheduleId == null) return;

      final DoseToggleOutcome outcome = await db.toggleDoseGiven(
        scheduleId: scheduleId,
        forceGiven: true,
      );
      await handleStockTransitionAlert(
        parentName: parentName,
        outcome: outcome,
      );
    } catch (error, stackTrace) {
      AppLogger.recordError(
        error,
        stackTrace,
        context: 'notification_foreground_action',
      );
    }
  }

  Future<AndroidScheduleMode> _resolveAndroidScheduleMode() async {
    if (!Platform.isAndroid) {
      return AndroidScheduleMode.inexactAllowWhileIdle;
    }
    try {
      final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
          _plugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      final bool canExact =
          await androidPlugin?.canScheduleExactNotifications() ?? false;
      return canExact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;
    } catch (error, stackTrace) {
      AppLogger.recordError(
        error,
        stackTrace,
        context: 'exact_alarm_permission_check',
      );
      return AndroidScheduleMode.inexactAllowWhileIdle;
    }
  }

  /// Computes the next wall-clock [tz.TZDateTime] instance for [hour]:[minute].
  tz.TZDateTime nextInstanceOfTime(
    int hour,
    int minute, {
    tz.TZDateTime? nowOverride,
  }) {
    if (!_timezonesInitialized) {
      tz_data.initializeTimeZones();
      tz.setLocalLocation(
        _resolveOffsetFallbackLocation(DateTime.now().timeZoneOffset),
      );
      _timezonesInitialized = true;
      _timezoneResolved = true;
    }
    final tz.TZDateTime now = nowOverride ?? tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour.clamp(0, 23),
      minute.clamp(0, 59),
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  /// Schedules a daily recurring reminder for [scheduleId] (`1..499999`).
  Future<void> scheduleDailyDose({
    required int scheduleId,
    required String parentName,
    required Tablet tablet,
    required int hour,
    required int minute,
  }) async {
    await ensureLocalTimezone();
    if (!_isBackgroundIsolate) {
      await requestPermissions();
    }

    final String payload = jsonEncode(<String, Object?>{
      'scheduleId': scheduleId,
      'parentName': parentName,
      'tabletId': tablet.id,
    });

    final AndroidScheduleMode scheduleMode = await _resolveAndroidScheduleMode();
    final tz.TZDateTime scheduledDate = nextInstanceOfTime(hour, minute);

    const NotificationDetails details = NotificationDetails(
      android: AndroidNotificationDetails(
        kDoseChannelId,
        'Daily Dose Reminders',
        channelDescription: 'Daily medication reminder alarms',
        importance: Importance.max,
        priority: Priority.high,
        actions: <AndroidNotificationAction>[
          AndroidNotificationAction(
            kMarkGivenActionId,
            'Mark Given',
            showsUserInterface: false,
            cancelNotification: true,
          ),
        ],
      ),
      iOS: DarwinNotificationDetails(
        categoryIdentifier: kIosDoseCategoryId,
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        presentBanner: true,
        presentList: true,
        interruptionLevel: InterruptionLevel.timeSensitive,
      ),
    );

    try {
      await _plugin.zonedSchedule(
        id: scheduleId,
        title: '$parentName • ${tablet.tabletName}',
        body: '${tablet.dosageNote} (${tablet.pendingQuantity} left)',
        scheduledDate: scheduledDate,
        notificationDetails: details,
        androidScheduleMode: scheduleMode,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: payload,
      );
    } catch (error, stackTrace) {
      AppLogger.recordError(
        error,
        stackTrace,
        context: 'schedule_daily_dose',
      );
    }
  }

  /// Cancels a daily dose alarm by its [scheduleId].
  Future<void> cancelSchedule(int scheduleId) async {
    try {
      await _plugin.cancel(id: scheduleId);
    } catch (error, stackTrace) {
      AppLogger.recordError(error, stackTrace, context: 'cancel_schedule');
    }
  }

  /// Cancels any pending or active refill alert for [tabletId].
  Future<void> cancelRefillAlert(int tabletId) async {
    try {
      await _plugin.cancel(id: kRefillIdOffset + tabletId);
    } catch (error, stackTrace) {
      AppLogger.recordError(
        error,
        stackTrace,
        context: 'cancel_refill_alert',
      );
    }
  }

  /// Fires or cancels three-tier refill alerts based on [outcome.stockTier].
  Future<void> handleStockTransitionAlert({
    required String parentName,
    required DoseToggleOutcome outcome,
  }) async {
    final Tablet tablet = outcome.tablet;
    final int refillId = kRefillIdOffset + tablet.id;

    switch (outcome.stockTier) {
      case StockTier.finished:
        const NotificationDetails finishedDetails = NotificationDetails(
          android: AndroidNotificationDetails(
            kRefillChannelId,
            'Refill Alerts',
            channelDescription: 'Low-stock and empty strip alerts',
            importance: Importance.max,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
            presentBanner: true,
            presentList: true,
            interruptionLevel: InterruptionLevel.timeSensitive,
          ),
        );
        try {
          await _plugin.show(
            id: refillId,
            title: "$parentName's ${tablet.tabletName} is finished",
            body: '0 tablets left — Buy a new strip today!',
            notificationDetails: finishedDetails,
          );
        } catch (error, stackTrace) {
          AppLogger.recordError(
            error,
            stackTrace,
            context: 'show_finished_alert',
          );
        }

      case StockTier.lowStock:
        await ensureLocalTimezone();
        final AndroidScheduleMode scheduleMode =
            await _resolveAndroidScheduleMode();
        const NotificationDetails lowDetails = NotificationDetails(
          android: AndroidNotificationDetails(
            kRefillChannelId,
            'Refill Alerts',
            channelDescription: 'Low-stock and empty strip alerts',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
            presentBanner: true,
            presentList: true,
            interruptionLevel: InterruptionLevel.timeSensitive,
          ),
        );
        try {
          await _plugin.zonedSchedule(
            id: refillId,
            title: '$parentName • ${tablet.tabletName} running low',
            body: '${tablet.pendingQuantity} left — Plan a refill soon.',
            scheduledDate: nextInstanceOfTime(9, 0),
            notificationDetails: lowDetails,
            androidScheduleMode: scheduleMode,
          );
        } catch (error, stackTrace) {
          AppLogger.recordError(
            error,
            stackTrace,
            context: 'schedule_low_stock_alert',
          );
        }

      case StockTier.normal:
        await cancelRefillAlert(tablet.id);
    }
  }

  /// Shows or cancels the pinned `● LIVE` ongoing notification (`880001`).
  Future<void> setPinnedLiveNextDose({
    required bool enabled,
    String? parentName,
    ScheduledTabletItem? nextDose,
  }) async {
    if (!enabled || nextDose == null || parentName == null) {
      try {
        await _plugin.cancel(id: kLiveNotificationId);
      } catch (error, stackTrace) {
        AppLogger.recordError(
          error,
          stackTrace,
          context: 'cancel_live_surface',
        );
      }
      return;
    }

    final String hh = nextDose.schedule.hour.toString().padLeft(2, '0');
    final String mm = nextDose.schedule.minute.toString().padLeft(2, '0');

    const NotificationDetails liveDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        kLiveChannelId,
        'Live Next Dose',
        channelDescription: 'Pinned ongoing next-dose status card',
        importance: Importance.low,
        priority: Priority.low,
        ongoing: true,
        autoCancel: false,
        onlyAlertOnce: true,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: false,
        presentBadge: false,
        presentSound: false,
        presentList: true,
      ),
    );

    try {
      await _plugin.show(
        id: kLiveNotificationId,
        title: '● LIVE • Next: $parentName ($hh:$mm)',
        body:
            '${nextDose.tablet.tabletName} • ${nextDose.tablet.dosageNote} (${nextDose.tablet.pendingQuantity} left)',
        notificationDetails: liveDetails,
      );
    } catch (error, stackTrace) {
      AppLogger.recordError(
        error,
        stackTrace,
        context: 'show_live_surface',
      );
    }
  }
}
