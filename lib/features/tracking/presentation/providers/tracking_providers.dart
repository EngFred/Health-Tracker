import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:health_tracker_app/features/tracking/isolate_entry_points.dart';
import 'dart:isolate';
import '../../domain/entities/workout.dart';
import '../../data/datasources/tracking_remote_data_source.dart';
import '../../data/datasources/tracking_local_data_source.dart';
import '../../data/repositories/tracking_repository_impl.dart';
import '../../domain/usecases/log_workout_usecase.dart';
import '../../domain/usecases/get_recent_workouts_usecase.dart';
import '../../domain/usecases/sync_steps_usecase.dart';
import '../../domain/repositories/tracking_repository.dart';

final trackingRemoteDataSourceProvider = Provider<TrackingRemoteDataSource>(
  (ref) => TrackingRemoteDataSource(),
);
final trackingLocalDataSourceProvider = Provider<TrackingLocalDataSource>(
  (ref) => TrackingLocalDataSource(),
);

final trackingRepositoryProvider = Provider<TrackingRepository>((ref) {
  final remote = ref.watch(trackingRemoteDataSourceProvider);
  final local = ref.watch(trackingLocalDataSourceProvider);
  return TrackingRepositoryImpl(
    remoteDataSource: remote,
    localDataSource: local,
  );
});

final logWorkoutUseCaseProvider = Provider<LogWorkoutUseCase>(
  (ref) => LogWorkoutUseCase(ref.watch(trackingRepositoryProvider)),
);
final getRecentWorkoutsUseCaseProvider = Provider<GetRecentWorkoutsUseCase>(
  (ref) => GetRecentWorkoutsUseCase(ref.watch(trackingRepositoryProvider)),
);
final syncStepsUseCaseProvider = Provider<SyncStepsUseCase>(
  (ref) => SyncStepsUseCase(ref.watch(trackingRepositoryProvider)),
);

// Step stream provider
final stepStreamProvider = StreamProvider<int>(
  (ref) => ref.watch(trackingRepositoryProvider).getStepStream(),
);

// Recent workouts provider
final recentWorkoutsProvider = FutureProvider<List<Workout>>((ref) async {
  final usecase = ref.watch(getRecentWorkoutsUseCaseProvider);
  final result = await usecase(limit: 10);
  return result.fold((failure) => <Workout>[], (workouts) => workouts);
});

// Isolate state provider
final trackingIsolateProvider = StateProvider<Isolate?>((ref) => null);

// Provider to spawn isolate
final spawnIsolateProvider = Provider<void>((ref) {
  final sendPort = ReceivePort();
  Isolate.spawn(backgroundStepIsolate, sendPort.sendPort);
  ref.read(trackingIsolateProvider.notifier).state =
      Isolate.current; // Track active isolate
});

// Provider for syncing steps via compute (family for steps input)
final syncStepsProvider = FutureProvider.family<int, int>((ref, steps) async {
  final usecase = ref.watch(syncStepsUseCaseProvider);
  final result = await usecase(steps);
  return result.fold((failure) => 0, (cal) => cal);
});
