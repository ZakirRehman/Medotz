import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// Parent or family member profile card in the caregiver deck.
class Parents extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 40)();
  TextColumn get relationLabel =>
      text().withDefault(const Constant('Parent'))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

/// Medicine and strip inventory tracked per parent.
class Tablets extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get parentId =>
      integer().references(Parents, #id, onDelete: KeyAction.cascade)();
  TextColumn get tabletName => text().withLength(min: 1, max: 80)();
  TextColumn get dosageNote => text().withDefault(const Constant('1 tab'))();
  IntColumn get pendingQuantity => integer().withDefault(const Constant(10))();
  IntColumn get dosePerIntake => integer().withDefault(const Constant(1))();
  IntColumn get lowStockThreshold => integer().withDefault(const Constant(5))();
  TextColumn get purposeSummary => text().nullable()();
  TextColumn get usageInstructions => text().nullable()();
  TextColumn get infoSource => text().nullable()();
}

/// Offline-first SQLite cache for OpenFDA medicine lookups (schemaVersion 2).
class MedicineCache extends Table {
  TextColumn get cacheKey => text()();
  TextColumn get genericName => text().withDefault(const Constant(''))();
  TextColumn get brandName => text().withDefault(const Constant(''))();
  TextColumn get purposeSummary => text().withDefault(const Constant(''))();
  TextColumn get usageInstructions => text().withDefault(const Constant(''))();
  TextColumn get infoSource => text().withDefault(const Constant('OpenFDA'))();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {cacheKey};
}

/// Daily scheduled reminder slot for a tablet (ID doubles as OS alarm ID).
class DoseSchedules extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get tabletId =>
      integer().references(Tablets, #id, onDelete: KeyAction.cascade)();
  IntColumn get hour => integer()();
  IntColumn get minute => integer()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}

/// Calendar-day intake confirmation log enforcing idempotent daily check-offs.
class DoseLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get scheduleId =>
      integer().references(DoseSchedules, #id, onDelete: KeyAction.cascade)();
  TextColumn get dateKey => text()();
  DateTimeColumn get takenAt => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {scheduleId, dateKey},
      ];
}

/// Three-tier stock alert classification derived from pendingQuantity.
enum StockTier { normal, lowStock, finished }

StockTier computeStockTier(Tablet tablet) {
  if (tablet.pendingQuantity <= 0) {
    return StockTier.finished;
  }
  if (tablet.pendingQuantity <= tablet.lowStockThreshold) {
    return StockTier.lowStock;
  }
  return StockTier.normal;
}

/// Combined view model for a scheduled tablet row on a parent's deck card.
class ScheduledTabletItem {
  const ScheduledTabletItem({
    required this.tablet,
    required this.schedule,
    required this.givenToday,
  });

  final Tablet tablet;
  final DoseSchedule schedule;
  final bool givenToday;

  StockTier get stockTier => computeStockTier(tablet);
}

/// Result returned from atomic dose confirmation or same-day undo.
class DoseToggleOutcome {
  const DoseToggleOutcome({
    required this.tablet,
    required this.givenToday,
    required this.stockTier,
  });

  final Tablet tablet;
  final bool givenToday;
  final StockTier stockTier;
}

@DriftDatabase(
  tables: [Parents, Tablets, DoseSchedules, DoseLogs, MedicineCache],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.addColumn(tablets, tablets.purposeSummary);
            await m.addColumn(tablets, tablets.usageInstructions);
            await m.addColumn(tablets, tablets.infoSource);
            await m.createTable(medicineCache);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  static QueryExecutor _openConnection() {
    return LazyDatabase(() async {
      final Directory dir = await getApplicationDocumentsDirectory();
      final File file = File(p.join(dir.path, 'medotz.sqlite'));
      return NativeDatabase.createInBackground(file);
    });
  }

  /// Returns the local calendar date formatted as `YYYY-MM-DD`.
  static String todayKey([DateTime? now]) {
    final DateTime local = (now ?? DateTime.now()).toLocal();
    final String y = local.year.toString().padLeft(4, '0');
    final String m = local.month.toString().padLeft(2, '0');
    final String d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Streams all parent profiles ordered by [Parents.sortOrder].
  Stream<List<Parent>> watchParents() {
    return (select(parents)
          ..orderBy([
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .watch();
  }

  /// Streams active dose schedules for [parentId] joined against [dateKey].
  Stream<List<ScheduledTabletItem>> watchParentSchedule(
    int parentId, {
    String? dateKey,
  }) {
    final String activeDateKey = dateKey ?? todayKey();
    final query = select(doseSchedules).join([
      innerJoin(tablets, tablets.id.equalsExp(doseSchedules.tabletId)),
      leftOuterJoin(
        doseLogs,
        doseLogs.scheduleId.equalsExp(doseSchedules.id) &
            doseLogs.dateKey.equals(activeDateKey),
      ),
    ])
      ..where(
        tablets.parentId.equals(parentId) & doseSchedules.isActive.equals(true),
      );

    return query.watch().map((rows) {
      final items = rows.map((row) {
        final Tablet tablet = row.readTable(tablets);
        final DoseSchedule schedule = row.readTable(doseSchedules);
        final DoseLog? log = row.readTableOrNull(doseLogs);
        return ScheduledTabletItem(
          tablet: tablet,
          schedule: schedule,
          givenToday: log != null,
        );
      }).toList();

      items.sort((a, b) {
        if (a.givenToday != b.givenToday) {
          return a.givenToday ? 1 : -1;
        }
        final int timeA = a.schedule.hour * 60 + a.schedule.minute;
        final int timeB = b.schedule.hour * 60 + b.schedule.minute;
        if (timeA != timeB) {
          return timeA.compareTo(timeB);
        }
        return a.schedule.id.compareTo(b.schedule.id);
      });

      return items;
    });
  }

  /// Atomically marks a scheduled dose as given or undoes today's intake.
  Future<DoseToggleOutcome> toggleDoseGiven({
    required int scheduleId,
    bool? forceGiven,
    DateTime? atTime,
  }) {
    return transaction(() async {
      final DoseSchedule schedule = await (select(doseSchedules)
            ..where((s) => s.id.equals(scheduleId)))
          .getSingle();
      final Tablet tablet = await (select(tablets)
            ..where((t) => t.id.equals(schedule.tabletId)))
          .getSingle();

      final DateTime timestamp = atTime ?? DateTime.now();
      final String dateKey = todayKey(timestamp);
      final DoseLog? existingLog = await (select(doseLogs)
            ..where(
              (l) => l.scheduleId.equals(scheduleId) & l.dateKey.equals(dateKey),
            ))
          .getSingleOrNull();

      final bool currentlyGiven = existingLog != null;
      final bool targetGiven = forceGiven ?? !currentlyGiven;

      if (targetGiven == currentlyGiven) {
        return DoseToggleOutcome(
          tablet: tablet,
          givenToday: currentlyGiven,
          stockTier: computeStockTier(tablet),
        );
      }

      if (targetGiven) {
        await into(doseLogs).insert(
          DoseLogsCompanion.insert(
            scheduleId: scheduleId,
            dateKey: dateKey,
            takenAt: timestamp,
          ),
        );

        final int updatedQty =
            (tablet.pendingQuantity - tablet.dosePerIntake).clamp(0, 100000);
        await (update(tablets)..where((t) => t.id.equals(tablet.id))).write(
          TabletsCompanion(pendingQuantity: Value(updatedQty)),
        );

        final Tablet updatedTablet = await (select(tablets)
              ..where((t) => t.id.equals(tablet.id)))
            .getSingle();

        return DoseToggleOutcome(
          tablet: updatedTablet,
          givenToday: true,
          stockTier: computeStockTier(updatedTablet),
        );
      } else {
        await (delete(doseLogs)..where((l) => l.id.equals(existingLog!.id)))
            .go();

        final int restoredQty =
            (tablet.pendingQuantity + tablet.dosePerIntake).clamp(0, 100000);
        await (update(tablets)..where((t) => t.id.equals(tablet.id))).write(
          TabletsCompanion(pendingQuantity: Value(restoredQty)),
        );

        final Tablet updatedTablet = await (select(tablets)
              ..where((t) => t.id.equals(tablet.id)))
            .getSingle();

        return DoseToggleOutcome(
          tablet: updatedTablet,
          givenToday: false,
          stockTier: computeStockTier(updatedTablet),
        );
      }
    });
  }

  /// Updates the wall-clock hour and minute for a scheduled dose slot.
  Future<void> updateScheduleTime({
    required int scheduleId,
    required int hour,
    required int minute,
  }) async {
    await (update(doseSchedules)..where((s) => s.id.equals(scheduleId))).write(
      DoseSchedulesCompanion(
        hour: Value(hour.clamp(0, 23)),
        minute: Value(minute.clamp(0, 59)),
      ),
    );
  }

  /// Atomically adds [addedQuantity] tablets to [tabletId] stock.
  Future<Tablet> restockTablet({
    required int tabletId,
    required int addedQuantity,
  }) {
    return transaction(() async {
      final Tablet tablet = await (select(tablets)
            ..where((t) => t.id.equals(tabletId)))
          .getSingle();
      if (addedQuantity <= 0) {
        return tablet;
      }
      final int updatedQty =
          (tablet.pendingQuantity + addedQuantity).clamp(0, 100000);
      await (update(tablets)..where((t) => t.id.equals(tabletId))).write(
        TabletsCompanion(pendingQuantity: Value(updatedQty)),
      );
      return (select(tablets)..where((t) => t.id.equals(tabletId))).getSingle();
    });
  }

  /// Seeds default Mom and Dad profiles with a sample tablet when empty.
  Future<void> seedDefaultParentsIfEmpty() {
    return transaction(() async {
      final List<Parent> existing = await (select(parents)..limit(1)).get();
      if (existing.isNotEmpty) {
        return;
      }

      final int momId = await into(parents).insert(
        ParentsCompanion.insert(
          name: 'Mom',
          relationLabel: const Value('Mother'),
          sortOrder: const Value(0),
        ),
      );

      await into(parents).insert(
        ParentsCompanion.insert(
          name: 'Dad',
          relationLabel: const Value('Father'),
          sortOrder: const Value(1),
        ),
      );

      final int tabletId = await into(tablets).insert(
        TabletsCompanion.insert(
          parentId: momId,
          tabletName: 'Metformin 500mg',
          dosageNote: const Value('1 tab after breakfast'),
          pendingQuantity: const Value(12),
          dosePerIntake: const Value(1),
          lowStockThreshold: const Value(5),
        ),
      );

      await into(doseSchedules).insert(
        DoseSchedulesCompanion.insert(
          tabletId: tabletId,
          hour: 8,
          minute: 30,
        ),
      );
    });
  }
}
