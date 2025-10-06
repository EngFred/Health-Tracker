import 'package:dartz/dartz.dart';
import 'package:health_tracker_app/core/error/failures.dart';
import '../entities/workout.dart';

abstract class TrackingRepository {
  /// Starts step counting stream.
  Stream<int> getStepStream();

  /// Logs a workout.
  Future<Either<Failure, Workout>> logWorkout(Workout workout);

  /// Gets recent workouts.
  Future<Either<Failure, List<Workout>>> getRecentWorkouts({int limit = 10});
}
