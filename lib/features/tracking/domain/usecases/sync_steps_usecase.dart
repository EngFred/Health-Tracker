import 'package:dartz/dartz.dart';
import 'package:health_tracker_app/core/error/failures.dart';
import 'package:health_tracker_app/core/utils/isolate_utils.dart';
import '../entities/workout.dart';
import '../repositories/tracking_repository.dart';

class SyncStepsUseCase {
  final TrackingRepository repository;

  const SyncStepsUseCase(this.repository);

  Future<Either<Failure, int>> call(int steps) async {
    // Business: Create workout from steps
    final estimatedDistance = steps / 2000.0; // Rough km
    final args = [steps, estimatedDistance.round()]; // For compute

    // Use compute for heavy calorie calc (off-main thread)
    final caloriesBurned = await computeSafely<int>(calculateCalories, args);

    final workout = Workout(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: 'walking',
      duration: const Duration(hours: 1), // Estimate
      distance: estimatedDistance,
      caloriesBurned: caloriesBurned,
      startTime: DateTime.now(),
    );
    final result = await repository.logWorkout(workout);
    return result.fold(
      (failure) => Left(failure),
      (logged) => Right(logged.caloriesBurned),
    );
  }
}
