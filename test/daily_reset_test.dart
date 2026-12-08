import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medots/core/database/app_database.dart';
import 'package:medots/core/database/dose_inventory_extension.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'Midnight dateKey rollover resets givenToday while preserving pendingQuantity',
    () async {
      final int parentId = await db.upsertParent(
        name: 'Dad',
        relationLabel: 'Father',
      );
      final int tabletId = await db.createTabletWithSchedules(
        parentId: parentId,
        tabletName: 'Metformin 500mg',
        dosageNote: '1 tab after breakfast',
        pendingQuantity: 10,
        dosePerIntake: 1,
        lowStockThreshold: 3,
        timeSlots: const [(hour: 8, minute: 30)],
      );

      final DoseSchedule schedule =
          (await db.getSchedulesForTablet(tabletId)).single;

      // Check off on 2026-12-08.
      await db.toggleDoseGiven(
        scheduleId: schedule.id,
        atTime: DateTime(2026, 12, 8, 8, 35),
      );

      // Duplicate forceGiven on the same dateKey must remain idempotent.
      final DoseToggleOutcome duplicate = await db.toggleDoseGiven(
        scheduleId: schedule.id,
        forceGiven: true,
        atTime: DateTime(2026, 12, 8, 9, 0),
      );
      expect(duplicate.tablet.pendingQuantity, 9);

      // Same-day view shows givenToday == true and pendingQuantity == 9.
      final List<ScheduledTabletItem> dayOne = await db
          .watchParentSchedule(parentId, dateKey: '2026-12-08')
          .first;
      expect(dayOne.single.givenToday, isTrue);
      expect(dayOne.single.tablet.pendingQuantity, 9);

      // Next-day view resets givenToday == false while preserving 9 tablets left.
      final List<ScheduledTabletItem> dayTwoBefore = await db
          .watchParentSchedule(parentId, dateKey: '2026-12-09')
          .first;
      expect(dayTwoBefore.single.givenToday, isFalse);
      expect(dayTwoBefore.single.tablet.pendingQuantity, 9);

      // Checking off on 2026-12-09 decrements to 8 without altering 2026-12-08.
      await db.toggleDoseGiven(
        scheduleId: schedule.id,
        atTime: DateTime(2026, 12, 9, 8, 30),
      );

      final List<ScheduledTabletItem> dayTwoAfter = await db
          .watchParentSchedule(parentId, dateKey: '2026-12-09')
          .first;
      final List<ScheduledTabletItem> dayOneStillGiven = await db
          .watchParentSchedule(parentId, dateKey: '2026-12-08')
          .first;

      expect(dayTwoAfter.single.givenToday, isTrue);
      expect(dayTwoAfter.single.tablet.pendingQuantity, 8);
      expect(dayOneStillGiven.single.givenToday, isTrue);
    },
  );
}
