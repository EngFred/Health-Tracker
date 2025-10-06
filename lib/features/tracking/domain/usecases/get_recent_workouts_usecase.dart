import 'package:dartz/dartz.dart';
import 'package:health_tracker_app/core/error/failures.dart';
import '../entities/workout.dart';
import '../repositories/tracking_repository.dart';

class GetRecentWorkoutsUseCase {
  final TrackingRepository repository;

  const GetRecentWorkoutsUseCase(this.repository);

  Future<Either<Failure, List<Workout>>> call({int limit = 10}) async {
    return await repository.getRecentWorkouts(limit: limit);
  }
}
