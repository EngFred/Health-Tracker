import 'package:health_tracker_app/core/constants/app_constants.dart';
import 'package:health_tracker_app/core/utils/logger.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/dashboard_model.dart';

extension DateTimeStartOfDay on DateTime {
  DateTime get startOfDay => DateTime(year, month, day);
}

class DashboardLocalDataSource {
  static const String _summaryKey = 'daily_summary';
  late Box _box;

  Future<void> init() async {
    _box = await Hive.openBox(AppConstants.dailyLogsCollection);
  }

  Future<void> cacheSummary(DashboardModel summary) async {
    try {
      await _box.put(
        summary.date.startOfDay.millisecondsSinceEpoch.toString(),
        summary.toJson(),
      );
    } catch (e) {
      throw Exception('Cache summary failed: $e');
    }
  }

  DashboardModel? getCachedSummary(DateTime date) {
    try {
      final json = _box.get(date.startOfDay.millisecondsSinceEpoch.toString());
      if (json == null) return null;
      return DashboardModel.fromJson(json as Map<String, dynamic>);
    } catch (e) {
      AppLogger.error('Get cached summary error: $e');
      return null;
    }
  }
}
