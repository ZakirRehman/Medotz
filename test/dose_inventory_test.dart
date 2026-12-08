import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medots/core/database/app_database.dart';
import 'package:medots/core/database/dose_inventory_extension.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('createTabletWithSchedules inserts tablet and sorted schedule slots',
      () async {
    final int parentId = await db.upsertParent(
      name: 'Mom',
      relationLabel: 'Mother',
    );

    final int tabletId = await db.createTabletWithSchedules(
      parentId: parentId,
      tabletName: 'Aspirin 75mg',
      dosageNote: '1 tab after food',
      pendingQuantity: 15,
      dosePerIntake: 1,
      lowStockThreshold: 5,
      timeSlots: const [
        (hour: 20, minute: 30),
        (hour: 8, minute: 0),
      ],
    );

    final List<DoseSchedule> schedules =
        await db.getSchedulesForTablet(tabletId);
    expect(schedules.length, 2);
    expect((schedules[0].hour, schedules[0].minute), (8, 0));
    expect((schedules[1].hour, schedules[1].minute), (20, 30));

    final List<ScheduledTabletItem> items =
        await db.watchParentSchedule(parentId).first;
    expect(items.length, 2);
    expect(items.first.tablet.tabletName, 'Aspirin 75mg');
    expect(items.first.stockTier, StockTier.normal);
  });

  test(
      'updateTabletWithSchedules updates tablet fields and preserves untouched slot logs',
      () async {
    final int parentId = await db.upsertParent(
      name: 'Mom',
      relationLabel: 'Mother',
    );
    final int tabletId = await db.createTabletWithSchedules(
      parentId: parentId,
      tabletName: 'Metformin',
      dosageNote: '1 tab',
      pendingQuantity: 10,
      dosePerIntake: 1,
      lowStockThreshold: 4,
      timeSlots: const [
        (hour: 8, minute: 0),
        (hour: 20, minute: 0),
      ],
    );

    final List<DoseSchedule> initialSchedules =
        await db.getSchedulesForTablet(tabletId);
    await db.toggleDoseGiven(
      scheduleId: initialSchedules.first.id,
      forceGiven: true,
    );

    await db.updateTabletWithSchedules(
      tabletId: tabletId,
      tabletName: 'Metformin XR 500mg',
      dosageNote: '1 tab with meal',
      pendingQuantity: 9,
      dosePerIntake: 1,
      lowStockThreshold: 4,
      timeSlots: const [
        (hour: 8, minute: 0),
        (hour: 21, minute: 15),
      ],
    );

    final List<ScheduledTabletItem> updatedItems =
        await db.watchParentSchedule(parentId).first;
    expect(updatedItems.length, 2);
    // Uncompleted 21:15 sorts first; completed 08:00 stays at bottom.
    expect(updatedItems[0].tablet.tabletName, 'Metformin XR 500mg');
    expect(updatedItems[0].givenToday, isFalse);
    expect(
      (updatedItems[0].schedule.hour, updatedItems[0].schedule.minute),
      (21, 15),
    );
    expect(updatedItems[1].givenToday, isTrue);
    expect(
      (updatedItems[1].schedule.hour, updatedItems[1].schedule.minute),
      (8, 0),
    );
  });

  test('logExtraDose deducts stock clamped at 0 without changing DoseLogs',
      () async {
    final int parentId = await db.upsertParent(
      name: 'Dad',
      relationLabel: 'Father',
    );
    final int tabletId = await db.createTabletWithSchedules(
      parentId: parentId,
      tabletName: 'Paracetamol 500mg',
      dosageNote: 'As needed',
      pendingQuantity: 3,
      dosePerIntake: 2,
      lowStockThreshold: 2,
      timeSlots: const [(hour: 9, minute: 0)],
    );

    final DoseToggleOutcome first = await db.logExtraDose(tabletId: tabletId);
    expect(first.tablet.pendingQuantity, 1);
    expect(first.stockTier, StockTier.lowStock);
    expect(first.givenToday, isFalse);

    final DoseToggleOutcome second =
        await db.logExtraDose(tabletId: tabletId, customAmount: 5);
    expect(second.tablet.pendingQuantity, 0);
    expect(second.stockTier, StockTier.finished);

    final List<ScheduledTabletItem> items =
        await db.watchParentSchedule(parentId).first;
    expect(items.single.givenToday, isFalse);
  });

  test('adjustStockDelta and restockTablet transition stock tiers accurately',
      () async {
    final int parentId = await db.upsertParent(
      name: 'Mom',
      relationLabel: 'Mother',
    );
    final int tabletId = await db.createTabletWithSchedules(
      parentId: parentId,
      tabletName: 'Vitamin D3',
      dosageNote: '1 tab',
      pendingQuantity: 2,
      dosePerIntake: 1,
      lowStockThreshold: 2,
      timeSlots: const [(hour: 10, minute: 0)],
    );

    expect(
      (await db.adjustStockDelta(tabletId: tabletId, delta: 1)).stockTier,
      StockTier.normal,
    );
    expect(
      (await db.adjustStockDelta(tabletId: tabletId, delta: -1)).stockTier,
      StockTier.lowStock,
    );
    expect(
      (await db.adjustStockDelta(tabletId: tabletId, delta: -5)).stockTier,
      StockTier.finished,
    );

    final Tablet afterNoOpRestock = await db.restockTablet(
      tabletId: tabletId,
      addedQuantity: 0,
    );
    expect(afterNoOpRestock.pendingQuantity, 0);

    final Tablet afterRestock = await db.restockTablet(
      tabletId: tabletId,
      addedQuantity: 20,
    );
    expect(afterRestock.pendingQuantity, 20);
    expect(computeStockTier(afterRestock), StockTier.normal);
  });

  test('upsertParent, reorderParents, and deleteParent preserve constraints',
      () async {
    final int momId = await db.upsertParent(
      name: 'Mom',
      relationLabel: 'Mother',
    );
    final int dadId = await db.upsertParent(
      name: 'Dad',
      relationLabel: 'Father',
    );

    await db.upsertParent(
      id: momId,
      name: 'Amma',
      relationLabel: 'Mom',
    );

    await db.reorderParents([dadId, momId]);
    List<Parent> ordered = await db.watchParents().first;
    expect(ordered.map((p) => p.name).toList(), ['Dad', 'Amma']);

    expect(await db.deleteParent(dadId), isTrue);
    ordered = await db.watchParents().first;
    expect(ordered.length, 1);
    expect(ordered.single.id, momId);

    // Deleting the last remaining parent is blocked.
    expect(await db.deleteParent(momId), isFalse);
    ordered = await db.watchParents().first;
    expect(ordered.length, 1);
  });
}
