import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medots/core/database/app_database.dart';
import 'package:medots/core/database/database_provider.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Metadata describing an exported local Medotz JSON snapshot file.
class BackupFileInfo {
  const BackupFileInfo({
    required this.file,
    required this.fileName,
    required this.modifiedAt,
    required this.byteSize,
  });

  final File file;
  final String fileName;
  final DateTime modifiedAt;
  final int byteSize;
}

/// Offline-only JSON snapshot exporter and transactional database restorer.
class LocalBackupService {
  const LocalBackupService(this._db);

  final AppDatabase _db;

  /// Serializes all parents, tablets, and daily schedules into formatted JSON.
  Future<String> buildSnapshotJson() async {
    final List<Parent> parents = await (_db.select(_db.parents)
          ..orderBy([
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .get();
    final List<Tablet> tablets = await (_db.select(_db.tablets)
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
    final List<DoseSchedule> schedules = await (_db.select(_db.doseSchedules)
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();

    final Map<String, Object?> payload = <String, Object?>{
      'app': 'Medotz',
      'schemaVersion': _db.schemaVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'parents': parents
          .map(
            (Parent p) => <String, Object?>{
              'id': p.id,
              'name': p.name,
              'relationLabel': p.relationLabel,
              'sortOrder': p.sortOrder,
            },
          )
          .toList(),
      'tablets': tablets
          .map(
            (Tablet t) => <String, Object?>{
              'id': t.id,
              'parentId': t.parentId,
              'tabletName': t.tabletName,
              'dosageNote': t.dosageNote,
              'pendingQuantity': t.pendingQuantity,
              'dosePerIntake': t.dosePerIntake,
              'lowStockThreshold': t.lowStockThreshold,
              if (t.purposeSummary != null) 'purposeSummary': t.purposeSummary,
              if (t.usageInstructions != null)
                'usageInstructions': t.usageInstructions,
              if (t.infoSource != null) 'infoSource': t.infoSource,
            },
          )
          .toList(),
      'schedules': schedules
          .map(
            (DoseSchedule s) => <String, Object?>{
              'id': s.id,
              'tabletId': s.tabletId,
              'hour': s.hour,
              'minute': s.minute,
              'isActive': s.isActive,
            },
          )
          .toList(),
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Exports a snapshot to `medotz_backup_<timestamp>.json` on local storage.
  Future<BackupFileInfo> exportSnapshot({Directory? overrideDir}) async {
    final Directory dir = overrideDir ?? await getApplicationDocumentsDirectory();
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    final String formattedJson = await buildSnapshotJson();
    int timestampMs = DateTime.now().millisecondsSinceEpoch;
    File targetFile = File(
      p.join(dir.path, 'medotz_backup_$timestampMs.json'),
    );
    while (await targetFile.exists()) {
      timestampMs++;
      targetFile = File(
        p.join(dir.path, 'medotz_backup_$timestampMs.json'),
      );
    }

    await targetFile.writeAsString(formattedJson, flush: true);
    final FileStat stat = await targetFile.stat();

    return BackupFileInfo(
      file: targetFile,
      fileName: p.basename(targetFile.path),
      modifiedAt: stat.modified,
      byteSize: stat.size,
    );
  }

  /// Lists all `medotz_backup_*.json` files sorted newest-first.
  Future<List<BackupFileInfo>> listSavedBackups({Directory? overrideDir}) async {
    final Directory dir = overrideDir ?? await getApplicationDocumentsDirectory();
    if (!await dir.exists()) {
      return const <BackupFileInfo>[];
    }

    final List<FileSystemEntity> entities = await dir.list().toList();
    final List<BackupFileInfo> results = <BackupFileInfo>[];

    for (final FileSystemEntity entity in entities) {
      if (entity is! File) continue;
      final String name = p.basename(entity.path);
      if (!name.startsWith('medotz_backup_') || !name.endsWith('.json')) {
        continue;
      }
      final FileStat stat = await entity.stat();
      results.add(
        BackupFileInfo(
          file: entity,
          fileName: name,
          modifiedAt: stat.modified,
          byteSize: stat.size,
        ),
      );
    }

    results.sort((BackupFileInfo a, BackupFileInfo b) {
      final int dateCmp = b.modifiedAt.compareTo(a.modifiedAt);
      if (dateCmp != 0) return dateCmp;
      return b.fileName.compareTo(a.fileName);
    });

    return results;
  }

  /// Validates [rawJson] and replaces all database rows transactionally.
  Future<void> restoreFromJsonString(String rawJson) async {
    final dynamic decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Backup JSON must be an object.');
    }

    final dynamic rawParents = decoded['parents'];
    final dynamic rawTablets = decoded['tablets'];
    final dynamic rawSchedules = decoded['schedules'];

    if (rawParents is! List || rawTablets is! List || rawSchedules is! List) {
      throw const FormatException(
        'Backup JSON must contain parents, tablets, and schedules lists.',
      );
    }

    final Set<int> parentIds = <int>{};
    final List<ParentsCompanion> parentCompanions = <ParentsCompanion>[];
    for (final dynamic entry in rawParents) {
      if (entry is! Map<String, dynamic>) {
        throw const FormatException('Each parent entry must be a JSON object.');
      }
      final int id = _requireInt(entry, 'id');
      final String name = _requireNonEmptyString(entry, 'name');
      final String relation =
          (entry['relationLabel'] as String?)?.trim().isNotEmpty == true
              ? (entry['relationLabel'] as String).trim()
              : 'Parent';
      final int sortOrder = (entry['sortOrder'] as num?)?.toInt() ?? 0;

      parentIds.add(id);
      parentCompanions.add(
        ParentsCompanion(
          id: Value<int>(id),
          name: Value<String>(name),
          relationLabel: Value<String>(relation),
          sortOrder: Value<int>(sortOrder),
        ),
      );
    }

    final Set<int> tabletIds = <int>{};
    final List<TabletsCompanion> tabletCompanions = <TabletsCompanion>[];
    for (final dynamic entry in rawTablets) {
      if (entry is! Map<String, dynamic>) {
        throw const FormatException('Each tablet entry must be a JSON object.');
      }
      final int id = _requireInt(entry, 'id');
      final int parentId = _requireInt(entry, 'parentId');
      if (!parentIds.contains(parentId)) {
        throw FormatException(
          'Tablet $id references missing parentId $parentId.',
        );
      }
      final String tabletName = _requireNonEmptyString(entry, 'tabletName');
      final String dosageNote =
          (entry['dosageNote'] as String?)?.trim().isNotEmpty == true
              ? (entry['dosageNote'] as String).trim()
              : '1 tab';
      final int pendingQuantity =
          ((entry['pendingQuantity'] as num?)?.toInt() ?? 10).clamp(0, 100000);
      final int dosePerIntake =
          ((entry['dosePerIntake'] as num?)?.toInt() ?? 1).clamp(1, 1000);
      final int lowStockThreshold =
          ((entry['lowStockThreshold'] as num?)?.toInt() ?? 5)
              .clamp(0, 100000);
      final String? purposeSummary =
          (entry['purposeSummary'] as String?)?.trim().isNotEmpty == true
              ? (entry['purposeSummary'] as String).trim()
              : null;
      final String? usageInstructions =
          (entry['usageInstructions'] as String?)?.trim().isNotEmpty == true
              ? (entry['usageInstructions'] as String).trim()
              : null;
      final String? infoSource =
          (entry['infoSource'] as String?)?.trim().isNotEmpty == true
              ? (entry['infoSource'] as String).trim()
              : null;

      tabletIds.add(id);
      tabletCompanions.add(
        TabletsCompanion(
          id: Value<int>(id),
          parentId: Value<int>(parentId),
          tabletName: Value<String>(tabletName),
          dosageNote: Value<String>(dosageNote),
          pendingQuantity: Value<int>(pendingQuantity),
          dosePerIntake: Value<int>(dosePerIntake),
          lowStockThreshold: Value<int>(lowStockThreshold),
          purposeSummary: Value<String?>(purposeSummary),
          usageInstructions: Value<String?>(usageInstructions),
          infoSource: Value<String?>(infoSource),
        ),
      );
    }

    final List<DoseSchedulesCompanion> scheduleCompanions =
        <DoseSchedulesCompanion>[];
    for (final dynamic entry in rawSchedules) {
      if (entry is! Map<String, dynamic>) {
        throw const FormatException(
          'Each schedule entry must be a JSON object.',
        );
      }
      final int id = _requireInt(entry, 'id');
      final int tabletId = _requireInt(entry, 'tabletId');
      if (!tabletIds.contains(tabletId)) {
        throw FormatException(
          'Schedule $id references missing tabletId $tabletId.',
        );
      }
      final int hour = _requireInt(entry, 'hour').clamp(0, 23);
      final int minute = _requireInt(entry, 'minute').clamp(0, 59);
      final bool isActive = (entry['isActive'] as bool?) ?? true;

      scheduleCompanions.add(
        DoseSchedulesCompanion(
          id: Value<int>(id),
          tabletId: Value<int>(tabletId),
          hour: Value<int>(hour),
          minute: Value<int>(minute),
          isActive: Value<bool>(isActive),
        ),
      );
    }

    await _db.transaction(() async {
      await _db.delete(_db.doseLogs).go();
      await _db.delete(_db.doseSchedules).go();
      await _db.delete(_db.tablets).go();
      await _db.delete(_db.parents).go();

      for (final ParentsCompanion parent in parentCompanions) {
        await _db.into(_db.parents).insert(parent);
      }
      for (final TabletsCompanion tablet in tabletCompanions) {
        await _db.into(_db.tablets).insert(tablet);
      }
      for (final DoseSchedulesCompanion schedule in scheduleCompanions) {
        await _db.into(_db.doseSchedules).insert(schedule);
      }
    });
  }

  static int _requireInt(Map<String, dynamic> map, String key) {
    final dynamic value = map[key];
    if (value is int) return value;
    if (value is num) return value.toInt();
    throw FormatException('Missing or invalid integer field "$key".');
  }

  static String _requireNonEmptyString(Map<String, dynamic> map, String key) {
    final dynamic value = map[key];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    throw FormatException('Missing or empty string field "$key".');
  }
}

final localBackupServiceProvider = Provider<LocalBackupService>((ref) {
  return LocalBackupService(ref.watch(databaseProvider));
});
