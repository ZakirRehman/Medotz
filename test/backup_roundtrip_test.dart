import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medots/core/backup/local_backup_service.dart';
import 'package:medots/core/database/app_database.dart';
import 'package:medots/core/database/dose_inventory_extension.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('medotz_backup_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'exportSnapshot and restoreFromJsonString preserve parents, tablets, stock, and schedules',
    () async {
      final AppDatabase sourceDb = AppDatabase(NativeDatabase.memory());
      final LocalBackupService sourceBackup = LocalBackupService(sourceDb);

      final int momId = await sourceDb.upsertParent(
        name: 'Mom',
        relationLabel: 'Mother',
      );
      final int dadId = await sourceDb.upsertParent(
        name: 'Dad',
        relationLabel: 'Father',
      );

      final int t1 = await sourceDb.createTabletWithSchedules(
        parentId: momId,
        tabletName: 'Metformin 500mg',
        dosageNote: '1 tab after breakfast',
        pendingQuantity: 14,
        dosePerIntake: 1,
        lowStockThreshold: 5,
        timeSlots: const [(hour: 8, minute: 30), (hour: 20, minute: 30)],
        purposeSummary: 'Helps manage blood sugar levels.',
        usageInstructions: 'Take orally with morning and evening meals.',
        infoSource: 'OpenFDA Drug Label',
      );
      final int t2 = await sourceDb.createTabletWithSchedules(
        parentId: momId,
        tabletName: 'Vitamin D3',
        dosageNote: '1 capsule',
        pendingQuantity: 3,
        dosePerIntake: 1,
        lowStockThreshold: 4,
        timeSlots: const [(hour: 13, minute: 0)],
      );
      final int t3 = await sourceDb.createTabletWithSchedules(
        parentId: dadId,
        tabletName: 'Atorvastatin 20mg',
        dosageNote: '2 tabs at bedtime',
        pendingQuantity: 0,
        dosePerIntake: 2,
        lowStockThreshold: 6,
        timeSlots: const [(hour: 22, minute: 15)],
      );

      final BackupFileInfo info = await sourceBackup.exportSnapshot(
        overrideDir: tempDir,
      );
      expect(info.fileName, startsWith('medotz_backup_'));
      expect(info.fileName, endsWith('.json'));
      expect(info.byteSize, greaterThan(0));

      final List<BackupFileInfo> listed = await sourceBackup.listSavedBackups(
        overrideDir: tempDir,
      );
      expect(listed.length, 1);
      expect(listed.single.fileName, info.fileName);

      final String rawJson = await info.file.readAsString();
      await sourceDb.close();

      // Restore into a fresh database containing different existing data.
      final AppDatabase restoredDb = AppDatabase(NativeDatabase.memory());
      await restoredDb.seedDefaultParentsIfEmpty();
      final LocalBackupService restoredBackup = LocalBackupService(restoredDb);

      await restoredBackup.restoreFromJsonString(rawJson);

      final List<Parent> parents = await restoredDb.watchParents().first;
      expect(parents.length, 2);
      expect(parents.map((p) => (p.id, p.name, p.relationLabel)).toList(), [
        (momId, 'Mom', 'Mother'),
        (dadId, 'Dad', 'Father'),
      ]);

      final List<Tablet> tablets = await restoredDb.select(restoredDb.tablets).get();
      expect(tablets.length, 3);
      final Tablet restoredT1 = tablets.firstWhere((t) => t.id == t1);
      expect(restoredT1.pendingQuantity, 14);
      expect(restoredT1.purposeSummary, 'Helps manage blood sugar levels.');
      expect(
        restoredT1.usageInstructions,
        'Take orally with morning and evening meals.',
      );
      expect(restoredT1.infoSource, 'OpenFDA Drug Label');
      expect(
        tablets.firstWhere((t) => t.id == t2).lowStockThreshold,
        4,
      );
      final Tablet restoredT3 = tablets.firstWhere((t) => t.id == t3);
      expect(restoredT3.parentId, dadId);
      expect(restoredT3.pendingQuantity, 0);
      expect(restoredT3.dosePerIntake, 2);
      expect(restoredT3.lowStockThreshold, 6);

      final List<DoseSchedule> schedules =
          await restoredDb.select(restoredDb.doseSchedules).get();
      expect(schedules.length, 4);

      final List<ScheduledTabletItem> momSchedule =
          await restoredDb.watchParentSchedule(momId).first;
      expect(momSchedule.length, 3);
      expect(
        momSchedule
            .map((e) => (e.schedule.hour, e.schedule.minute))
            .toList(),
        [(8, 30), (13, 0), (20, 30)],
      );

      final List<ScheduledTabletItem> dadSchedule =
          await restoredDb.watchParentSchedule(dadId).first;
      expect(dadSchedule.length, 1);
      expect(
        (dadSchedule.single.schedule.hour, dadSchedule.single.schedule.minute),
        (22, 15),
      );

      await restoredDb.close();
    },
  );

  test(
    'Malformed JSON throws FormatException without wiping existing database rows',
    () async {
      final AppDatabase db = AppDatabase(NativeDatabase.memory());
      await db.seedDefaultParentsIfEmpty();
      final LocalBackupService backupService = LocalBackupService(db);

      await expectLater(
        backupService.restoreFromJsonString('{not valid json'),
        throwsA(isA<FormatException>()),
      );

      await expectLater(
        backupService.restoreFromJsonString('{"parents": []}'),
        throwsA(isA<FormatException>()),
      );

      await expectLater(
        backupService.restoreFromJsonString(
          '{"parents": [], "tablets": [{"id": 1, "parentId": 999, "tabletName": "Orphan"}], "schedules": []}',
        ),
        throwsA(isA<FormatException>()),
      );

      // Existing seeded rows remain completely untouched.
      final List<Parent> parents = await db.watchParents().first;
      expect(parents.map((p) => p.name).toList(), ['Mom', 'Dad']);

      await db.close();
    },
  );
}
