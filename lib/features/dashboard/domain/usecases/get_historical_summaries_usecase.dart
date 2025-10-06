import 'package:dartz/dartz.dart';
import 'package:health_tracker_app/core/error/failures.dart';
import '../entities/daily_summary.dart';
import '../repositories/dashboard_repository.dart';

class GetHistoricalSummariesUseCase {
  final DashboardRepository repository;

  const GetHistoricalSummariesUseCase(this.repository);

  Future<Either<Failure, List<DailySummary>>> call({int days = 7}) async {
    return await repository.getHistoricalSummaries(days: days);
  }
}
