import 'package:health_tracker_app/core/constants/app_constants.dart';
import 'package:health_tracker_app/core/utils/logger.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/tracking_model.dart';

class TrackingLocalDataSource {
  late Box _box;

  Future<void> init() async {
    _box = await Hive.openBox(AppConstants.dailyLogsCollection);
  }

  Future<void> cacheWorkout(TrackingModel workout) async {
    await _box.put(workout.id, workout.toJson());
  }

  List<TrackingModel> getCachedWorkouts({int limit = 10}) {
    try {
      final keys = _box.keys.toList()
        ..sort((a, b) => (b as String).compareTo(a as String)); // Recent first
      return keys
          .take(limit)
          .map(
            (key) =>
                TrackingModel.fromJson(_box.get(key) as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      AppLogger.error('Get cached workouts error: $e');
      return [];
    }
  }
}
