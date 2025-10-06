import 'package:dartz/dartz.dart';
import 'package:health_tracker_app/core/error/failures.dart';
import '../entities/workout.dart';
import '../repositories/tracking_repository.dart';

class LogWorkoutUseCase {
  final TrackingRepository repository;

  const LogWorkoutUseCase(this.repository);

  Future<Either<Failure, Workout>> call(Workout workout) async {
    // Validation (e.g., duration > 0)
    if (workout.duration.inMinutes < 1) {
      return Left(ValidationFailure('Workout must be at least 1 minute'));
    }
    return await repository.logWorkout(workout);
  }
}
