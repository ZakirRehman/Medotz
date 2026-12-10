import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medots/core/database/app_database.dart';
import 'package:medots/core/medicine/medicine_info_service.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('fetchByName parses OpenFDA label and caches result in SQLite v2',
      () async {
    int networkCalls = 0;
    final MedicineInfoService service = MedicineInfoService(
      db,
      httpGet: (Uri uri, Duration timeout) async {
        networkCalls++;
        expect(timeout, const Duration(seconds: 4));
        expect(uri.host, 'api.fda.gov');
        final String searchQuery = uri.queryParameters['search'] ?? '';
        if (searchQuery.contains('"Metformin"')) {
          return (
            statusCode: 200,
            body: jsonEncode(<String, Object?>{
              'results': [
                {
                  'openfda': {
                    'brand_name': ['GLUCOPHAGE'],
                    'generic_name': ['METFORMIN HYDROCHLORIDE'],
                  },
                  'indications_and_usage': [
                    '1 INDICATIONS AND USAGE Metformin is indicated as an adjunct to diet and exercise to improve glycemic control in adults with type 2 diabetes mellitus.',
                  ],
                  'dosage_and_administration': [
                    '2 DOSAGE AND ADMINISTRATION Take orally with meals to reduce gastrointestinal side effects.',
                  ],
                },
              ],
            }),
          );
        }
        return (statusCode: 404, body: '{"error":{"code":"NOT_FOUND"}}');
      },
    );

    final MedicineInfoResult? first = await service.fetchByName(
      'Metformin 500mg',
    );
    expect(first, isNotNull);
    expect(first!.displayName, 'Glucophage');
    expect(first.genericName, 'Metformin Hydrochloride');
    expect(first.purposeSummary, contains('glycemic control'));
    expect(first.usageInstructions, contains('Take orally with meals'));
    expect(first.infoSource, 'OpenFDA Drug Label');
    expect(first.fromCache, isFalse);
    expect(networkCalls, 2);

    // Offline service sharing the same SQLite DB must serve from cache.
    final MedicineInfoService offlineService = MedicineInfoService(
      db,
      httpGet: (Uri uri, Duration timeout) async {
        throw const SocketException('Offline');
      },
    );
    final MedicineInfoResult? cached =
        await offlineService.fetchByName('  metformin   500mg ');
    expect(cached, isNotNull);
    expect(cached!.fromCache, isTrue);
    expect(cached.displayName, 'Glucophage');
    expect(cached.purposeSummary, contains('glycemic control'));
    expect(cached.usageInstructions, contains('Take orally with meals'));
  });

  test('formatNdcCandidates normalizes UPC-A, EAN-13, 10/11-digit & hyphenated NDCs',
      () {
    expect(
      MedicineInfoService.formatNdcCandidates('0069-3150-83'),
      containsAll(<String>['0069-3150-83', '0069-3150']),
    );
    // 12-digit UPC-A starting with '3' + 10-digit NDC '0069315083' + check '7'.
    expect(
      MedicineInfoService.formatNdcCandidates('300693150837'),
      containsAll(<String>['0069-3150-83', '0069-3150', '00693-150-83']),
    );
    // 13-digit EAN-13 starting with '03' + 10-digit NDC '0069315083' + check '7'.
    expect(
      MedicineInfoService.formatNdcCandidates('0300693150837'),
      containsAll(<String>['0069-3150-83', '0069-3150']),
    );
    // 11-digit HIPAA 5-4-2 NDC.
    expect(
      MedicineInfoService.formatNdcCandidates('00069315083'),
      containsAll(<String>['00069-3150-83', '0069-3150-83']),
    );
  });

  test('fetchByBarcode resolves OpenFDA NDC + Label and caches by barcode digits',
      () async {
    int networkCalls = 0;
    final MedicineInfoService service = MedicineInfoService(
      db,
      httpGet: (Uri uri, Duration timeout) async {
        networkCalls++;
        final String url = uri.toString();
        if (url.contains('/drug/ndc.json') && url.contains('0069-3150-83')) {
          return (
            statusCode: 200,
            body: jsonEncode(<String, Object?>{
              'results': [
                {
                  'brand_name': 'NORVASC',
                  'generic_name': 'AMLODIPINE BESYLATE',
                  'dosage_form': 'TABLET',
                  'route': ['ORAL'],
                  'pharm_class': ['Calcium Channel Blocker'],
                },
              ],
            }),
          );
        }
        if (url.contains('/drug/label.json')) {
          return (
            statusCode: 200,
            body: jsonEncode(<String, Object?>{
              'results': [
                {
                  'openfda': {
                    'brand_name': ['NORVASC'],
                    'generic_name': ['AMLODIPINE BESYLATE'],
                  },
                  'indications_and_usage': [
                    'Indicated for the treatment of hypertension and coronary artery disease.',
                  ],
                  'dosage_and_administration': [
                    'Usual initial antihypertensive dose is 5 mg orally once daily.',
                  ],
                },
              ],
            }),
          );
        }
        return (statusCode: 404, body: '{}');
      },
    );

    final MedicineInfoResult? result =
        await service.fetchByBarcode('300693150837');
    expect(result, isNotNull);
    expect(result!.displayName, 'Norvasc');
    expect(result.genericName, 'Amlodipine Besylate');
    expect(result.purposeSummary, contains('hypertension'));
    expect(result.usageInstructions, contains('5 mg orally once daily'));
    expect(result.infoSource, 'OpenFDA NDC + Label');
    expect(result.fromCache, isFalse);
    expect(networkCalls, greaterThanOrEqualTo(2));

    // Subsequent lookup must hit SQLite cache even when offline.
    final MedicineInfoService offline = MedicineInfoService(
      db,
      httpGet: (Uri uri, Duration timeout) async {
        throw TimeoutException('Timed out');
      },
    );
    final MedicineInfoResult? cached =
        await offline.fetchByBarcode('300693150837');
    expect(cached, isNotNull);
    expect(cached!.fromCache, isTrue);
    expect(cached.displayName, 'Norvasc');
  });

  test('offline timeout and network failure return null without crashing',
      () async {
    final MedicineInfoService timeoutService = MedicineInfoService(
      db,
      httpGet: (Uri uri, Duration timeout) async {
        throw TimeoutException('4s timeout');
      },
    );
    expect(await timeoutService.fetchByName('Atorvastatin'), isNull);
    expect(await timeoutService.fetchByBarcode('300693150837'), isNull);

    final MedicineInfoService socketService = MedicineInfoService(
      db,
      httpGet: (Uri uri, Duration timeout) async {
        throw const SocketException('No internet');
      },
    );
    expect(await socketService.fetchByName('Lisinopril'), isNull);
  });

  test('tryParseQrJson extracts structured prescription QR payloads', () {
    final MedicineInfoResult? parsed = MedicineInfoService.tryParseQrJson(
      '{"name": "Atorvastatin 20mg", "dosage": "1 tab at bedtime", "qty": 30, "time": "21:30"}',
    );
    expect(parsed, isNotNull);
    expect(parsed!.displayName, 'Atorvastatin 20mg');
    expect(parsed.dosageNote, '1 tab at bedtime');
    expect(parsed.suggestedQuantity, 30);
    expect(parsed.suggestedTime, (hour: 21, minute: 30));
    expect(parsed.infoSource, 'QR Prescription');

    expect(MedicineInfoService.tryParseQrJson('Metformin 500mg'), isNull);
  });

  test('SQLite schemaVersion 2 migration upgrades v1 database cleanly', () async {
    // Seed a genuine schemaVersion = 1 database before Drift v2 migration runs.
    final AppDatabase migratedDb = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute('''
            CREATE TABLE parents (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              relation_label TEXT NOT NULL DEFAULT 'Parent',
              sort_order INTEGER NOT NULL DEFAULT 0
            );
            CREATE TABLE tablets (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              parent_id INTEGER NOT NULL REFERENCES parents(id) ON DELETE CASCADE,
              tablet_name TEXT NOT NULL,
              dosage_note TEXT NOT NULL DEFAULT '1 tab',
              pending_quantity INTEGER NOT NULL DEFAULT 10,
              dose_per_intake INTEGER NOT NULL DEFAULT 1,
              low_stock_threshold INTEGER NOT NULL DEFAULT 5
            );
            CREATE TABLE dose_schedules (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              tablet_id INTEGER NOT NULL REFERENCES tablets(id) ON DELETE CASCADE,
              hour INTEGER NOT NULL,
              minute INTEGER NOT NULL,
              is_active INTEGER NOT NULL DEFAULT 1
            );
            CREATE TABLE dose_logs (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              schedule_id INTEGER NOT NULL REFERENCES dose_schedules(id) ON DELETE CASCADE,
              date_key TEXT NOT NULL,
              taken_at INTEGER NOT NULL,
              UNIQUE(schedule_id, date_key)
            );
            INSERT INTO parents (id, name, relation_label, sort_order)
              VALUES (1, 'Mom', 'Mother', 0);
            INSERT INTO tablets (id, parent_id, tablet_name, dosage_note, pending_quantity)
              VALUES (1, 1, 'Metformin 500mg', '1 tab after breakfast', 12);
            PRAGMA user_version = 1;
          ''');
        },
      ),
    );
    expect(migratedDb.schemaVersion, 2);

    final List<Tablet> tablets =
        await migratedDb.select(migratedDb.tablets).get();
    expect(tablets.length, 1);
    expect(tablets.single.tabletName, 'Metformin 500mg');
    expect(tablets.single.purposeSummary, isNull);
    expect(tablets.single.usageInstructions, isNull);
    expect(tablets.single.infoSource, isNull);

    // Verify MedicineCache table is operational post-migration.
    await migratedDb.into(migratedDb.medicineCache).insert(
          MedicineCacheCompanion.insert(
            cacheKey: 'name:metformin',
            brandName: const Value('Metformin'),
            purposeSummary: const Value('Blood sugar control'),
            cachedAt: DateTime.now(),
          ),
        );
    final List<MedicineCacheData> cacheRows =
        await migratedDb.select(migratedDb.medicineCache).get();
    expect(cacheRows.length, 1);
    expect(cacheRows.single.purposeSummary, 'Blood sugar control');

    await migratedDb.close();
  });
}
