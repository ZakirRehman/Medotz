import 'package:drift/drift.dart';
import 'package:medots/core/database/app_database.dart';
import 'package:medots/core/notifications/notification_service.dart';

/// Atomic Drift inventory, multi-slot schedule, and parent profile mutations.
extension DoseInventoryActions on AppDatabase {
  /// Returns the parent matching [parentId], or null if missing.
  Future<Parent?> getParentById(int parentId) {
    return (select(parents)..where((p) => p.id.equals(parentId)))
        .getSingleOrNull();
  }

  /// Returns the tablet matching [tabletId], or null if missing.
  Future<Tablet?> getTabletById(int tabletId) {
    return (select(tablets)..where((t) => t.id.equals(tabletId)))
        .getSingleOrNull();
  }

  /// Returns all schedules (ordered chronologically) for [tabletId].
  Future<List<DoseSchedule>> getSchedulesForTablet(int tabletId) async {
    final rows = await (select(doseSchedules)
          ..where((s) => s.tabletId.equals(tabletId)))
        .get();
    rows.sort((a, b) {
      final int timeA = a.hour * 60 + a.minute;
      final int timeB = b.hour * 60 + b.minute;
      if (timeA != timeB) return timeA.compareTo(timeB);
      return a.id.compareTo(b.id);
    });
    return rows;
  }

  /// Atomically creates a tablet and all of its daily schedule slots.
  Future<int> createTabletWithSchedules({
    required int parentId,
    required String tabletName,
    required String dosageNote,
    required int pendingQuantity,
    required int dosePerIntake,
    required int lowStockThreshold,
    required List<({int hour, int minute})> timeSlots,
    String? purposeSummary,
    String? usageInstructions,
    String? infoSource,
  }) {
    final String cleanName = tabletName.trim();
    final String cleanNote =
        dosageNote.trim().isEmpty ? '1 tab' : dosageNote.trim();
    final String? cleanPurpose = _cleanOptionalText(purposeSummary);
    final String? cleanUsage = _cleanOptionalText(usageInstructions);
    final String? cleanSource = _cleanOptionalText(infoSource);

    return transaction(() async {
      final int tabletId = await into(tablets).insert(
        TabletsCompanion.insert(
          parentId: parentId,
          tabletName: cleanName,
          dosageNote: Value(cleanNote),
          pendingQuantity: Value(pendingQuantity.clamp(0, 100000)),
          dosePerIntake: Value(dosePerIntake.clamp(1, 1000)),
          lowStockThreshold: Value(lowStockThreshold.clamp(0, 100000)),
          purposeSummary: Value(cleanPurpose),
          usageInstructions: Value(cleanUsage),
          infoSource: Value(cleanSource),
        ),
      );

      for (final slot in timeSlots) {
        await into(doseSchedules).insert(
          DoseSchedulesCompanion.insert(
            tabletId: tabletId,
            hour: slot.hour.clamp(0, 23),
            minute: slot.minute.clamp(0, 59),
          ),
        );
      }

      return tabletId;
    });
  }

  /// Atomically updates a tablet and reconciles its daily schedule slots.
  Future<void> updateTabletWithSchedules({
    required int tabletId,
    required String tabletName,
    required String dosageNote,
    required int pendingQuantity,
    required int dosePerIntake,
    required int lowStockThreshold,
    required List<({int hour, int minute})> timeSlots,
    String? purposeSummary,
    String? usageInstructions,
    String? infoSource,
  }) {
    final String cleanName = tabletName.trim();
    final String cleanNote =
        dosageNote.trim().isEmpty ? '1 tab' : dosageNote.trim();

    return transaction(() async {
      await (update(tablets)..where((t) => t.id.equals(tabletId))).write(
        TabletsCompanion(
          tabletName: Value(cleanName),
          dosageNote: Value(cleanNote),
          pendingQuantity: Value(pendingQuantity.clamp(0, 100000)),
          dosePerIntake: Value(dosePerIntake.clamp(1, 1000)),
          lowStockThreshold: Value(lowStockThreshold.clamp(0, 100000)),
          purposeSummary: purposeSummary != null
              ? Value(_cleanOptionalText(purposeSummary))
              : const Value.absent(),
          usageInstructions: usageInstructions != null
              ? Value(_cleanOptionalText(usageInstructions))
              : const Value.absent(),
          infoSource: infoSource != null
              ? Value(_cleanOptionalText(infoSource))
              : const Value.absent(),
        ),
      );

      final List<DoseSchedule> existing = await (select(doseSchedules)
            ..where((s) => s.tabletId.equals(tabletId))
            ..orderBy([(s) => OrderingTerm.asc(s.id)]))
          .get();

      final List<DoseSchedule> remainingExisting = List.of(existing);
      final List<({int hour, int minute})> slotsToInsert = [];

      // Preserve existing rows whose (hour, minute) did not change so today's
      // DoseLogs and schedule notification IDs remain intact.
      for (final slot in timeSlots) {
        final int normalizedHour = slot.hour.clamp(0, 23);
        final int normalizedMinute = slot.minute.clamp(0, 59);
        final int matchIndex = remainingExisting.indexWhere(
          (s) => s.hour == normalizedHour && s.minute == normalizedMinute,
        );
        if (matchIndex != -1) {
          final DoseSchedule matched = remainingExisting.removeAt(matchIndex);
          if (!matched.isActive) {
            await (update(doseSchedules)..where((s) => s.id.equals(matched.id)))
                .write(const DoseSchedulesCompanion(isActive: Value(true)));
          }
        } else {
          slotsToInsert.add((hour: normalizedHour, minute: normalizedMinute));
        }
      }

      for (final removed in remainingExisting) {
        await (delete(doseSchedules)..where((s) => s.id.equals(removed.id)))
            .go();
      }

      for (final slot in slotsToInsert) {
        await into(doseSchedules).insert(
          DoseSchedulesCompanion.insert(
            tabletId: tabletId,
            hour: slot.hour,
            minute: slot.minute,
          ),
        );
      }
    });
  }

  /// Updates cached medicine guidance fields on an existing tablet.
  Future<void> updateTabletMedicineInfo({
    required int tabletId,
    required String? purposeSummary,
    required String? usageInstructions,
    required String? infoSource,
  }) async {
    await (update(tablets)..where((t) => t.id.equals(tabletId))).write(
      TabletsCompanion(
        purposeSummary: Value(_cleanOptionalText(purposeSummary)),
        usageInstructions: Value(_cleanOptionalText(usageInstructions)),
        infoSource: Value(_cleanOptionalText(infoSource)),
      ),
    );
  }

  /// Deletes a tablet and cascades to its schedules and intake logs.
  Future<void> deleteTablet(int tabletId) async {
    await (delete(tablets)..where((t) => t.id.equals(tabletId))).go();
  }

  /// Atomically deducts an ad-hoc extra dose without altering scheduled DoseLogs.
  Future<DoseToggleOutcome> logExtraDose({
    required int tabletId,
    int? customAmount,
  }) {
    return transaction(() async {
      final Tablet tablet = await (select(tablets)
            ..where((t) => t.id.equals(tabletId)))
          .getSingle();

      final int amount = (customAmount ?? tablet.dosePerIntake).clamp(0, 100000);
      final int updatedQty =
          (tablet.pendingQuantity - amount).clamp(0, 100000);

      await (update(tablets)..where((t) => t.id.equals(tabletId))).write(
        TabletsCompanion(pendingQuantity: Value(updatedQty)),
      );

      final Tablet updatedTablet = await (select(tablets)
            ..where((t) => t.id.equals(tabletId)))
          .getSingle();

      return DoseToggleOutcome(
        tablet: updatedTablet,
        givenToday: false,
        stockTier: computeStockTier(updatedTablet),
      );
    });
  }

  /// Atomically adjusts tablet stock by [delta] (e.g. +1 or -1) clamped at 0.
  Future<DoseToggleOutcome> adjustStockDelta({
    required int tabletId,
    required int delta,
  }) {
    return transaction(() async {
      final Tablet tablet = await (select(tablets)
            ..where((t) => t.id.equals(tabletId)))
          .getSingle();

      final int updatedQty =
          (tablet.pendingQuantity + delta).clamp(0, 100000);

      await (update(tablets)..where((t) => t.id.equals(tabletId))).write(
        TabletsCompanion(pendingQuantity: Value(updatedQty)),
      );

      final Tablet updatedTablet = await (select(tablets)
            ..where((t) => t.id.equals(tabletId)))
          .getSingle();

      return DoseToggleOutcome(
        tablet: updatedTablet,
        givenToday: false,
        stockTier: computeStockTier(updatedTablet),
      );
    });
  }

  /// Creates or updates a parent profile, assigning the next sortOrder on insert.
  Future<int> upsertParent({
    int? id,
    required String name,
    required String relationLabel,
  }) {
    final String cleanName = name.trim();
    final String cleanRelation =
        relationLabel.trim().isEmpty ? 'Parent' : relationLabel.trim();

    return transaction(() async {
      if (id != null) {
        await (update(parents)..where((p) => p.id.equals(id))).write(
          ParentsCompanion(
            name: Value(cleanName),
            relationLabel: Value(cleanRelation),
          ),
        );
        return id;
      }

      final List<Parent> ordered = await (select(parents)
            ..orderBy([(p) => OrderingTerm.desc(p.sortOrder)])
            ..limit(1))
          .get();
      final int nextOrder = ordered.isEmpty ? 0 : ordered.first.sortOrder + 1;

      return into(parents).insert(
        ParentsCompanion.insert(
          name: cleanName,
          relationLabel: Value(cleanRelation),
          sortOrder: Value(nextOrder),
        ),
      );
    });
  }

  /// Deletes [parentId] only if more than 1 parent profile exists.
  Future<bool> deleteParent(int parentId) {
    return transaction(() async {
      final List<Parent> all = await select(parents).get();
      if (all.length <= 1) {
        return false;
      }
      await (delete(parents)..where((p) => p.id.equals(parentId))).go();
      return true;
    });
  }

  /// Sequentially updates [Parents.sortOrder] according to [orderedIds].
  Future<void> reorderParents(List<int> orderedIds) {
    return transaction(() async {
      for (int i = 0; i < orderedIds.length; i++) {
        await (update(parents)..where((p) => p.id.equals(orderedIds[i]))).write(
          ParentsCompanion(sortOrder: Value(i)),
        );
      }
    });
  }

  /// Schedules OS reminders for every active schedule row across all parents.
  Future<void> syncAllActiveAlarms(NotificationService notifications) async {
    final query = select(doseSchedules).join([
      innerJoin(tablets, tablets.id.equalsExp(doseSchedules.tabletId)),
      innerJoin(parents, parents.id.equalsExp(tablets.parentId)),
    ])
      ..where(doseSchedules.isActive.equals(true));

    final List<TypedResult> rows = await query.get();
    for (final row in rows) {
      final DoseSchedule schedule = row.readTable(doseSchedules);
      final Tablet tablet = row.readTable(tablets);
      final Parent parent = row.readTable(parents);

      await notifications.scheduleDailyDose(
        scheduleId: schedule.id,
        parentName: parent.name,
        tablet: tablet,
        hour: schedule.hour,
        minute: schedule.minute,
      );
    }
  }

  static String? _cleanOptionalText(String? value) {
    if (value == null) return null;
    final String trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
