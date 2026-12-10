import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medots/core/database/app_database.dart';
import 'package:medots/core/database/database_provider.dart';
import 'package:medots/core/error/app_logger.dart';

/// HTTP callback signature enabling deterministic offline/mock unit testing.
typedef MedicineHttpGet = Future<({int statusCode, String body})?> Function(
  Uri uri,
  Duration timeout,
);

/// Resolved medicine metadata returned from QR, OpenFDA, or SQLite v2 cache.
class MedicineInfoResult {
  const MedicineInfoResult({
    required this.displayName,
    this.genericName,
    this.brandName,
    this.dosageNote,
    this.purposeSummary = '',
    this.usageInstructions = '',
    this.infoSource = 'OpenFDA',
    this.fromCache = false,
    this.suggestedQuantity,
    this.suggestedTime,
  });

  final String displayName;
  final String? genericName;
  final String? brandName;
  final String? dosageNote;
  final String purposeSummary;
  final String usageInstructions;
  final String infoSource;
  final bool fromCache;
  final int? suggestedQuantity;
  final ({int hour, int minute})? suggestedTime;
}

/// Offline-first OpenFDA drug label & NDC lookup service backed by SQLite v2.
class MedicineInfoService {
  MedicineInfoService(
    this._db, {
    MedicineHttpGet? httpGet,
    this.networkTimeout = const Duration(seconds: 4),
  }) : _httpGet = httpGet ?? _defaultHttpGet;

  final AppDatabase _db;
  final MedicineHttpGet _httpGet;
  final Duration networkTimeout;

  static const String _labelBaseUrl = 'https://api.fda.gov/drug/label.json';
  static const String _ndcBaseUrl = 'https://api.fda.gov/drug/ndc.json';

  /// Looks up medicine info by brand or generic [name], checking cache first.
  Future<MedicineInfoResult?> fetchByName(String name) async {
    final String rawClean = name.trim();
    if (rawClean.isEmpty) return null;

    final String normalizedKey = _normalizeNameKey(rawClean);
    final MedicineCacheData? cached = await _readCache('name:$normalizedKey');
    if (cached != null) {
      return _fromCacheRow(cached, fallbackName: rawClean);
    }

    final List<String> searchTerms = _buildNameSearchTerms(rawClean);
    for (final String term in searchTerms) {
      final String encoded = Uri.encodeQueryComponent(
        'openfda.brand_name:"$term"+openfda.generic_name:"$term"',
      );
      final Uri uri = Uri.parse('$_labelBaseUrl?search=$encoded&limit=1');
      final Map<String, dynamic>? json = await _fetchJson(uri);
      final MedicineInfoResult? parsed = _parseLabelResponse(
        json,
        fallbackName: rawClean,
      );
      if (parsed != null) {
        await _writeCache('name:$normalizedKey', parsed);
        return parsed;
      }
    }

    return null;
  }

  /// Looks up medicine info by UPC/EAN/NDC [rawBarcode], checking cache first.
  Future<MedicineInfoResult?> fetchByBarcode(String rawBarcode) async {
    final String trimmed = rawBarcode.trim();
    if (trimmed.isEmpty) return null;

    final String digitsOnly = trimmed.replaceAll(RegExp(r'\D'), '');
    final String cacheId =
        digitsOnly.isNotEmpty ? digitsOnly : trimmed.toLowerCase();
    final MedicineCacheData? cached = await _readCache('barcode:$cacheId');
    if (cached != null) {
      return _fromCacheRow(cached, fallbackName: trimmed);
    }

    final List<String> candidates = formatNdcCandidates(trimmed);
    for (final String ndc in candidates) {
      final String ndcQuery = Uri.encodeQueryComponent(
        'package_ndc:"$ndc"+product_ndc:"$ndc"',
      );
      final Uri ndcUri = Uri.parse('$_ndcBaseUrl?search=$ndcQuery&limit=1');
      final Map<String, dynamic>? ndcJson = await _fetchJson(ndcUri);
      final MedicineInfoResult? ndcInfo = _parseNdcResponse(ndcJson);
      if (ndcInfo != null) {
        final MedicineInfoResult enriched = await _enrichWithLabel(ndcInfo);
        await _writeCache('barcode:$cacheId', enriched);
        return enriched;
      }

      final String labelQuery = Uri.encodeQueryComponent(
        'openfda.package_ndc:"$ndc"+openfda.product_ndc:"$ndc"',
      );
      final Uri labelUri =
          Uri.parse('$_labelBaseUrl?search=$labelQuery&limit=1');
      final Map<String, dynamic>? labelJson = await _fetchJson(labelUri);
      final MedicineInfoResult? labelInfo = _parseLabelResponse(
        labelJson,
        fallbackName: trimmed,
        infoSource: 'OpenFDA NDC Label',
      );
      if (labelInfo != null) {
        await _writeCache('barcode:$cacheId', labelInfo);
        return labelInfo;
      }
    }

    return null;
  }

  /// Parses a prescription/strip QR JSON payload when present, else returns null.
  static MedicineInfoResult? tryParseQrJson(String rawText) {
    final String trimmed = rawText.trim();
    if (!trimmed.startsWith('{') || !trimmed.endsWith('}')) {
      return null;
    }
    try {
      final dynamic decoded = jsonDecode(trimmed);
      if (decoded is! Map<String, dynamic>) return null;

      final String? name = _firstString(
        decoded,
        const ['name', 'tabletName', 'tablet', 'medicine', 'drug'],
      );
      if (name == null || name.isEmpty) return null;

      final String? dosage = _firstString(
        decoded,
        const ['dosage', 'dosageNote', 'dose', 'note'],
      );
      final String purpose = _firstString(
            decoded,
            const ['purpose', 'purposeSummary', 'reason', 'indication'],
          ) ??
          '';
      final String usage = _firstString(
            decoded,
            const ['usage', 'usageInstructions', 'instructions', 'directions'],
          ) ??
          '';

      int? qty;
      final dynamic rawQty =
          decoded['qty'] ?? decoded['quantity'] ?? decoded['pendingQuantity'];
      if (rawQty is num) {
        qty = rawQty.toInt().clamp(0, 100000);
      } else if (rawQty is String) {
        qty = int.tryParse(rawQty.trim())?.clamp(0, 100000);
      }

      ({int hour, int minute})? timeSlot;
      final String? rawTime =
          _firstString(decoded, const ['time', 'schedule', 'slot']);
      if (rawTime != null) {
        timeSlot = _parseClock24h(rawTime);
      }

      return MedicineInfoResult(
        displayName: name,
        brandName: name,
        dosageNote: dosage,
        purposeSummary: purpose,
        usageInstructions: usage,
        infoSource: 'QR Prescription',
        suggestedQuantity: qty,
        suggestedTime: timeSlot,
      );
    } catch (_) {
      return null;
    }
  }

  /// Converts UPC-A / EAN-13 / 10-digit / 11-digit / hyphenated strings into
  /// OpenFDA `package_ndc` and `product_ndc` search candidates.
  static List<String> formatNdcCandidates(String rawBarcode) {
    final String trimmed = rawBarcode.trim();
    if (trimmed.isEmpty) return const <String>[];

    final Set<String> candidates = <String>{};

    // Preserve pre-hyphenated NDC (e.g. 0069-3150-83 or 0069-3150).
    if (RegExp(r'^\d{4,5}-\d{3,4}(-\d{1,2})?$').hasMatch(trimmed)) {
      candidates.add(trimmed);
      final List<String> parts = trimmed.split('-');
      if (parts.length == 3) {
        candidates.add('${parts[0]}-${parts[1]}');
      }
    }

    final String digits = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      return candidates.toList(growable: false);
    }

    String? tenDigitNdc;
    if (digits.length == 12 && digits.startsWith('3')) {
      // UPC-A pharmaceutical barcode: '3' + 10-digit NDC + check digit.
      tenDigitNdc = digits.substring(1, 11);
    } else if (digits.length == 13 && digits.startsWith('03')) {
      // EAN-13 pharmaceutical barcode: '03' + 10-digit NDC + check digit.
      tenDigitNdc = digits.substring(2, 12);
    } else if (digits.length == 10) {
      tenDigitNdc = digits;
    } else if (digits.length == 11) {
      // 11-digit HIPAA 5-4-2 NDC -> derive 4-4-2, 5-3-2, 5-4-1 10-digit forms.
      if (digits[0] == '0') {
        _add10DigitSplits(digits.substring(1), candidates);
      }
      if (digits[5] == '0') {
        _add10DigitSplits(
          digits.substring(0, 5) + digits.substring(6),
          candidates,
        );
      }
      if (digits[9] == '0') {
        _add10DigitSplits(
          digits.substring(0, 9) + digits.substring(10),
          candidates,
        );
      }
      candidates.add(
        '${digits.substring(0, 5)}-${digits.substring(5, 9)}-${digits.substring(9, 11)}',
      );
      candidates.add('${digits.substring(0, 5)}-${digits.substring(5, 9)}');
    }

    if (tenDigitNdc != null) {
      _add10DigitSplits(tenDigitNdc, candidates);
    }

    return candidates.toList(growable: false);
  }

  static void _add10DigitSplits(String ten, Set<String> out) {
    if (ten.length != 10) return;
    // 4-4-2 format
    final String p44 = '${ten.substring(0, 4)}-${ten.substring(4, 8)}';
    out.add('$p44-${ten.substring(8, 10)}');
    out.add(p44);
    // 5-3-2 format
    final String p53 = '${ten.substring(0, 5)}-${ten.substring(5, 8)}';
    out.add('$p53-${ten.substring(8, 10)}');
    out.add(p53);
    // 5-4-1 format
    final String p54 = '${ten.substring(0, 5)}-${ten.substring(5, 9)}';
    out.add('$p54-${ten.substring(9, 10)}');
    out.add(p54);
  }

  Future<MedicineInfoResult> _enrichWithLabel(MedicineInfoResult ndc) async {
    final String? lookupName = ndc.genericName ?? ndc.brandName;
    if (lookupName == null || lookupName.isEmpty) {
      return ndc;
    }

    final String encoded = Uri.encodeQueryComponent(
      'openfda.brand_name:"$lookupName"+openfda.generic_name:"$lookupName"',
    );
    final Uri uri = Uri.parse('$_labelBaseUrl?search=$encoded&limit=1');
    final Map<String, dynamic>? labelJson = await _fetchJson(uri);
    final MedicineInfoResult? label = _parseLabelResponse(
      labelJson,
      fallbackName: ndc.displayName,
    );
    if (label == null) {
      return ndc;
    }

    return MedicineInfoResult(
      displayName: ndc.displayName,
      genericName: ndc.genericName ?? label.genericName,
      brandName: ndc.brandName ?? label.brandName,
      dosageNote: ndc.dosageNote ?? label.dosageNote,
      purposeSummary: label.purposeSummary.isNotEmpty
          ? label.purposeSummary
          : ndc.purposeSummary,
      usageInstructions: label.usageInstructions.isNotEmpty
          ? label.usageInstructions
          : ndc.usageInstructions,
      infoSource: 'OpenFDA NDC + Label',
    );
  }

  Future<MedicineCacheData?> _readCache(String key) {
    return (_db.select(_db.medicineCache)
          ..where((c) => c.cacheKey.equals(key)))
        .getSingleOrNull();
  }

  Future<void> _writeCache(String key, MedicineInfoResult info) async {
    await _db.into(_db.medicineCache).insertOnConflictUpdate(
          MedicineCacheCompanion.insert(
            cacheKey: key,
            genericName: Value(info.genericName ?? ''),
            brandName: Value(info.brandName ?? info.displayName),
            purposeSummary: Value(info.purposeSummary),
            usageInstructions: Value(info.usageInstructions),
            infoSource: Value(info.infoSource),
            cachedAt: DateTime.now(),
          ),
        );
  }

  static MedicineInfoResult _fromCacheRow(
    MedicineCacheData row, {
    required String fallbackName,
  }) {
    final String display = row.brandName.trim().isNotEmpty
        ? row.brandName.trim()
        : (row.genericName.trim().isNotEmpty
            ? row.genericName.trim()
            : fallbackName);
    return MedicineInfoResult(
      displayName: display,
      genericName: row.genericName.trim().isEmpty ? null : row.genericName,
      brandName: row.brandName.trim().isEmpty ? null : row.brandName,
      purposeSummary: row.purposeSummary,
      usageInstructions: row.usageInstructions,
      infoSource: row.infoSource,
      fromCache: true,
    );
  }

  Future<Map<String, dynamic>?> _fetchJson(Uri uri) async {
    try {
      final ({int statusCode, String body})? response = await _httpGet(
        uri,
        networkTimeout,
      ).timeout(networkTimeout);
      if (response == null || response.statusCode != 200) {
        return null;
      }
      final dynamic decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return null;
    } on TimeoutException catch (e, st) {
      AppLogger.recordError(e, st, context: 'MedicineInfoService.timeout');
      return null;
    } on SocketException catch (e, st) {
      AppLogger.recordError(e, st, context: 'MedicineInfoService.offline');
      return null;
    } catch (e, st) {
      AppLogger.recordError(e, st, context: 'MedicineInfoService.fetch');
      return null;
    }
  }

  static Future<({int statusCode, String body})?> _defaultHttpGet(
    Uri uri,
    Duration timeout,
  ) async {
    final HttpClient client = HttpClient()..connectionTimeout = timeout;
    try {
      final HttpClientRequest request =
          await client.getUrl(uri).timeout(timeout);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final HttpClientResponse response =
          await request.close().timeout(timeout);
      final String body =
          await response.transform(utf8.decoder).join().timeout(timeout);
      return (statusCode: response.statusCode, body: body);
    } finally {
      client.close(force: true);
    }
  }

  static MedicineInfoResult? _parseLabelResponse(
    Map<String, dynamic>? json, {
    required String fallbackName,
    String infoSource = 'OpenFDA Drug Label',
  }) {
    final List<dynamic>? results = json?['results'] as List<dynamic>?;
    if (results == null || results.isEmpty) return null;
    final dynamic first = results.first;
    if (first is! Map<String, dynamic>) return null;

    final Map<String, dynamic>? openfda =
        first['openfda'] as Map<String, dynamic>?;
    final String? brand = _firstArrayString(openfda?['brand_name']);
    final String? generic = _firstArrayString(openfda?['generic_name']);

    final String purposeRaw = _firstArrayString(first['purpose']) ??
        _firstArrayString(first['indications_and_usage']) ??
        '';
    final String usageRaw =
        _firstArrayString(first['dosage_and_administration']) ??
            _firstArrayString(first['directions']) ??
            _firstArrayString(first['when_using']) ??
            '';

    final String purpose = _summarizeClinicalText(purposeRaw, maxLength: 320);
    final String usage = _summarizeClinicalText(usageRaw, maxLength: 360);
    final String display = brand ?? generic ?? fallbackName;

    return MedicineInfoResult(
      displayName: _toTitleCase(display),
      genericName: generic != null ? _toTitleCase(generic) : null,
      brandName: brand != null ? _toTitleCase(brand) : null,
      purposeSummary: purpose,
      usageInstructions: usage,
      infoSource: infoSource,
    );
  }

  static MedicineInfoResult? _parseNdcResponse(Map<String, dynamic>? json) {
    final List<dynamic>? results = json?['results'] as List<dynamic>?;
    if (results == null || results.isEmpty) return null;
    final dynamic first = results.first;
    if (first is! Map<String, dynamic>) return null;

    final String? brand = (first['brand_name'] as String?)?.trim();
    final String? generic = (first['generic_name'] as String?)?.trim();
    final String? dosageForm = (first['dosage_form'] as String?)?.trim();
    final List<dynamic>? routes = first['route'] as List<dynamic>?;
    final List<dynamic>? pharmClasses = first['pharm_class'] as List<dynamic>?;

    final String display = (brand != null && brand.isNotEmpty)
        ? brand
        : ((generic != null && generic.isNotEmpty) ? generic : '');
    if (display.isEmpty) return null;

    final String purpose = pharmClasses != null && pharmClasses.isNotEmpty
        ? pharmClasses.take(2).join(', ')
        : '';
    final String usageParts = [
      if (dosageForm != null && dosageForm.isNotEmpty) dosageForm,
      if (routes != null && routes.isNotEmpty) routes.first.toString(),
    ].join(' • ');

    return MedicineInfoResult(
      displayName: _toTitleCase(display),
      genericName: generic != null ? _toTitleCase(generic) : null,
      brandName: brand != null ? _toTitleCase(brand) : null,
      purposeSummary: purpose,
      usageInstructions: usageParts,
      infoSource: 'OpenFDA NDC Directory',
    );
  }

  static String _normalizeNameKey(String name) {
    return name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  static List<String> _buildNameSearchTerms(String raw) {
    final String clean = raw.trim().replaceAll('"', '');
    final String stripped = clean
        .replaceAll(
          RegExp(r'\b\d+(\.\d+)?\s*(mg|mcg|g|ml|iu|%)\b', caseSensitive: false),
          '',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    return <String>{
      if (clean.isNotEmpty) clean,
      if (stripped.isNotEmpty) stripped,
    }.toList(growable: false);
  }

  static String? _firstArrayString(dynamic value) {
    if (value is List && value.isNotEmpty) {
      final String text = value.first.toString().trim();
      return text.isEmpty ? null : text;
    }
    return null;
  }

  static String? _firstString(Map<String, dynamic> map, List<String> keys) {
    for (final String key in keys) {
      final dynamic value = map[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return null;
  }

  static ({int hour, int minute})? _parseClock24h(String raw) {
    final RegExpMatch? match = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(
      raw.trim(),
    );
    if (match == null) return null;
    final int? hour = int.tryParse(match.group(1)!);
    final int? minute = int.tryParse(match.group(2)!);
    if (hour == null || minute == null) return null;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    return (hour: hour, minute: minute);
  }

  static String _summarizeClinicalText(String raw, {required int maxLength}) {
    String cleaned = raw
        .replaceAll(
          RegExp(
            r'^\s*\d+(\.\d+)?\s*(INDICATIONS AND USAGE|DOSAGE AND ADMINISTRATION|PURPOSE|DIRECTIONS)\s*',
            caseSensitive: false,
          ),
          '',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (cleaned.length <= maxLength) {
      return cleaned;
    }
    final String slice = cleaned.substring(0, maxLength);
    final int lastPeriod = slice.lastIndexOf('.');
    if (lastPeriod > maxLength ~/ 2) {
      return slice.substring(0, lastPeriod + 1).trim();
    }
    final int lastSpace = slice.lastIndexOf(' ');
    if (lastSpace > 0) {
      return '${slice.substring(0, lastSpace).trim()}...';
    }
    return '$slice...';
  }

  static String _toTitleCase(String input) {
    final List<String> words = input.trim().split(RegExp(r'\s+'));
    return words
        .map((w) {
          if (w.isEmpty) return w;
          if (w.length <= 2) return w.toUpperCase();
          return '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}';
        })
        .join(' ');
  }
}

/// Riverpod provider for the offline-first OpenFDA medicine service.
final medicineInfoServiceProvider = Provider<MedicineInfoService>((ref) {
  return MedicineInfoService(ref.watch(databaseProvider));
});
