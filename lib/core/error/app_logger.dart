import 'package:flutter/foundation.dart';

/// Non-fatal structured logger for UI, database, and background isolate events.
abstract final class AppLogger {
  static void recordError(
    Object error,
    StackTrace? stackTrace, {
    String context = 'general',
  }) {
    debugPrint('[Medotz][$context][ERROR] $error');
    if (stackTrace != null) {
      debugPrint(stackTrace.toString());
    }
  }

  static void info(String message, {String context = 'general'}) {
    debugPrint('[Medotz][$context][INFO] $message');
  }
}
