import 'package:flutter/foundation.dart';

/// Custom logger for consistent debugging. Use in dev mode only.
class AppLogger {
  static const String _tag = 'HealthTracker';

  /// Log info message.
  static void info(String message) {
    if (kDebugMode) {
      debugPrint('[$_tag][INFO] $message');
    }
  }

  /// Log error with stack trace.
  static void error(String message, [StackTrace? stackTrace]) {
    if (kDebugMode) {
      debugPrint('[$_tag][ERROR] $message');
      debugPrint('StackTrace: ${stackTrace ?? StackTrace.current}');
    }
  }

  /// Log warning.
  static void warning(String message) {
    if (kDebugMode) {
      debugPrint('[$_tag][WARN] $message');
    }
  }
}
