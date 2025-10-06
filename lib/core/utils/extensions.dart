import 'package:intl/intl.dart';

/// Extensions for String, DateTime, etc., for reusable helpers.
extension StringExtensions on String {
  /// Capitalize first letter (e.g., for titles).
  String get capitalize =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';

  /// Validate email format.
  bool get isValidEmail =>
      RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(this);
}

extension DateTimeExtensions on DateTime {
  /// Format for display (e.g., "Mon, Oct 6").
  String formatForDisplay() => DateFormat('EEE, MMM d', 'en_US').format(this);

  /// Get start of day (for daily logs).
  DateTime get startOfDay => DateTime(year, month, day);

  /// Get end of day.
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59);

  /// Days since a date (e.g., for streaks).
  int daysSince(DateTime other) => difference(other).inDays;
}
