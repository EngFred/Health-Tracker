import 'package:dartz/dartz.dart';
import 'package:health_tracker_app/core/error/failures.dart';
import '../../domain/entities/daily_summary.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_remote_data_source.dart';
import '../datasources/dashboard_local_data_source.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDataSource remoteDataSource;
  final DashboardLocalDataSource localDataSource;

  DashboardRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, DailySummary>> getDailySummary() async {
    try {
      final remoteSummary = await remoteDataSource.getDailySummary();
      await localDataSource.cacheSummary(remoteSummary);
      return Right(remoteSummary.toEntity());
    } on Exception catch (e) {
      // Fallback to local
      final localSummary = localDataSource.getCachedSummary(DateTime.now());
      if (localSummary != null) {
        return Right(localSummary.toEntity());
      }
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<DailySummary>>> getHistoricalSummaries({
    int days = 7,
  }) async {
    try {
      final remoteSummaries = await remoteDataSource.getHistoricalSummaries(
        days: days,
      );
      for (final summary in remoteSummaries) {
        await localDataSource.cacheSummary(summary);
      }
      return Right(remoteSummaries.map((m) => m.toEntity()).toList());
    } on Exception catch (_) {
      // Mock fallback for demo
      return Right([]); // Or load from local if implemented
    }
  }
}
