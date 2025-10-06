import 'package:dartz/dartz.dart';
import 'package:health_tracker_app/core/error/failures.dart';
import '../../domain/entities/workout.dart';
import '../../domain/repositories/tracking_repository.dart';
import '../datasources/tracking_remote_data_source.dart';
import '../datasources/tracking_local_data_source.dart';
import '../models/tracking_model.dart';

class TrackingRepositoryImpl implements TrackingRepository {
  final TrackingRemoteDataSource remoteDataSource;
  final TrackingLocalDataSource localDataSource;

  TrackingRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Stream<int> getStepStream() => remoteDataSource.getStepStream();

  @override
  Future<Either<Failure, Workout>> logWorkout(Workout workout) async {
    try {
      final model = TrackingModel.fromEntity(workout);
      final remoteModel = await remoteDataSource.logWorkout(model);
      await localDataSource.cacheWorkout(remoteModel);
      return Right(remoteModel.toEntity());
    } on Exception catch (_) {
      // Fallback to local
      final model = TrackingModel.fromEntity(workout);
      await localDataSource.cacheWorkout(model);
      return Right(model.toEntity());
    }
  }

  @override
  Future<Either<Failure, List<Workout>>> getRecentWorkouts({
    int limit = 10,
  }) async {
    try {
      final remoteWorkouts = await remoteDataSource.getRecentWorkouts(
        limit: limit,
      );
      return Right(remoteWorkouts.map((m) => m.toEntity()).toList());
    } on Exception catch (_) {
      final localWorkouts = localDataSource.getCachedWorkouts(limit: limit);
      return Right(localWorkouts.map((m) => m.toEntity()).toList());
    }
  }
}
