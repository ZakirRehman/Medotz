import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medots/core/database/app_database.dart';

/// Root Riverpod provider for the offline Drift SQLite database.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
