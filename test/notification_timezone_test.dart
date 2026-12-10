import 'package:flutter_test/flutter_test.dart';
import 'package:medots/core/notifications/notification_service.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  test('ensureLocalTimezone resolves IANA timezone cleanly', () async {
    final tz.Location loc = await NotificationService.instance
        .ensureLocalTimezone(
      getTimezoneIdentifier: () async => 'Asia/Karachi',
      deviceOffset: const Duration(hours: 5),
    );
    expect(loc.name, 'Asia/Karachi');
    expect(tz.local.name, 'Asia/Karachi');
  });

  test(
    'ensureLocalTimezone never leaves tz.local on UTC when device offset != 0',
    () async {
      final tz.Location onThrow = await NotificationService.instance
          .ensureLocalTimezone(
        getTimezoneIdentifier: () async => throw Exception('Plugin error'),
        deviceOffset: const Duration(hours: 5),
      );
      expect(onThrow.name, 'Asia/Karachi');
      expect(tz.local.name, isNot('UTC'));

      final tz.Location onBogusUtc = await NotificationService.instance
          .ensureLocalTimezone(
        getTimezoneIdentifier: () async => 'UTC',
        deviceOffset: const Duration(hours: -5),
      );
      expect(onBogusUtc.name, isNot('UTC'));
      expect(
        onBogusUtc.currentTimeZone.offset,
        const Duration(hours: -5),
      );
    },
  );

  test('nextInstanceOfTime schedules today if future else tomorrow', () async {
    await NotificationService.instance.ensureLocalTimezone(
      getTimezoneIdentifier: () async => 'Asia/Karachi',
      deviceOffset: const Duration(hours: 5),
    );
    final tz.TZDateTime morning = tz.TZDateTime(tz.local, 2026, 12, 10, 8, 0);

    final tz.TZDateTime sameDay = NotificationService.instance
        .nextInstanceOfTime(8, 30, nowOverride: morning);
    expect((sameDay.year, sameDay.month, sameDay.day, sameDay.hour, sameDay.minute),
        (2026, 12, 10, 8, 30));

    final tz.TZDateTime nextDay = NotificationService.instance
        .nextInstanceOfTime(7, 45, nowOverride: morning);
    expect((nextDay.year, nextDay.month, nextDay.day, nextDay.hour, nextDay.minute),
        (2026, 12, 11, 7, 45));
  });
}
