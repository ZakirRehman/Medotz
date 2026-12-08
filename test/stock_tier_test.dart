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
    'StockTier transitions across toggleDoseGiven, logExtraDose, and restockTablet',
    () async {
      final int parentId = await db.upsertParent(
        name: 'Mom',
        relationLabel: 'Mother',
      );
      final int tabletId = await db.createTabletWithSchedules(
        parentId: parentId,
        tabletName: 'Losartan 50mg',
        dosageNote: '1 tab daily',
        pendingQuantity: 6,
        dosePerIntake: 1,
        lowStockThreshold: 5,
        timeSlots: const [(hour: 8, minute: 0)],
      );

      final DoseSchedule schedule =
          (await db.getSchedulesForTablet(tabletId)).single;

      // Starts normal (6 > 5).
      List<ScheduledTabletItem> items =
          await db.watchParentSchedule(parentId).first;
      expect(items.single.stockTier, StockTier.normal);

      // Scheduled check-off drops stock to 5 (== lowStockThreshold) -> lowStock.
      final DoseToggleOutcome afterCheck = await db.toggleDoseGiven(
        scheduleId: schedule.id,
        atTime: DateTime(2026, 12, 8, 8, 5),
      );
      expect(afterCheck.tablet.pendingQuantity, 5);
      expect(afterCheck.stockTier, StockTier.lowStock);

      // Same-day undo restores stock to 6 -> normal.
      final DoseToggleOutcome afterUndo = await db.toggleDoseGiven(
        scheduleId: schedule.id,
        atTime: DateTime(2026, 12, 8, 8, 6),
      );
      expect(afterUndo.tablet.pendingQuantity, 6);
      expect(afterUndo.stockTier, StockTier.normal);

      // Extra dose of 2 drops stock to 4 -> lowStock.
      final DoseToggleOutcome afterExtraLow = await db.logExtraDose(
        tabletId: tabletId,
        customAmount: 2,
      );
      expect(afterExtraLow.tablet.pendingQuantity, 4);
      expect(afterExtraLow.stockTier, StockTier.lowStock);

      // Extra dose exceeding remaining stock clamps at 0 -> finished.
      final DoseToggleOutcome afterExtraEmpty = await db.logExtraDose(
        tabletId: tabletId,
        customAmount: 10,
      );
      expect(afterExtraEmpty.tablet.pendingQuantity, 0);
      expect(afterExtraEmpty.stockTier, StockTier.finished);

      // Partial restock within threshold stays lowStock (3 <= 5).
      final Tablet afterSmallRestock = await db.restockTablet(
        tabletId: tabletId,
        addedQuantity: 3,
      );
      expect(afterSmallRestock.pendingQuantity, 3);
      expect(computeStockTier(afterSmallRestock), StockTier.lowStock);

      // Full restock above threshold returns to normal (13 > 5).
      final Tablet afterFullRestock = await db.restockTablet(
        tabletId: tabletId,
        addedQuantity: 10,
      );
      expect(afterFullRestock.pendingQuantity, 13);
      expect(computeStockTier(afterFullRestock), StockTier.normal);
    },
  );
}
