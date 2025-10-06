import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:health_tracker_app/core/constants/app_constants.dart';
import 'package:health_tracker_app/core/utils/logger.dart';
import '../models/tracking_model.dart';
import 'package:pedometer/pedometer.dart';

class TrackingRemoteDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<TrackingModel> logWorkout(TrackingModel workout) async {
    try {
      await _firestore
          .collection(AppConstants.dailyLogsCollection)
          .doc(workout.id)
          .set(workout.toJson());
      return workout;
    } catch (e) {
      AppLogger.error('Remote log error: $e');
      rethrow;
    }
  }

  Future<List<TrackingModel>> getRecentWorkouts({int limit = 10}) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.dailyLogsCollection)
          .orderBy('start_time', descending: true)
          .limit(limit)
          .get();
      return snapshot.docs
          .map((doc) => TrackingModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      AppLogger.error('Remote recent workouts error: $e');
      return [];
    }
  }

  Stream<int> getStepStream() {
    Stream<StepCount> stepCountStream = Pedometer.stepCountStream;
    return stepCountStream.map((event) => event.steps);
  }
}
