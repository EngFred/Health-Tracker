import 'package:dartz/dartz.dart';
import 'package:health_tracker_app/core/error/failures.dart';
import '../entities/daily_summary.dart';
import '../repositories/dashboard_repository.dart';

class GetDailySummaryUseCase {
  final DashboardRepository repository;

  const GetDailySummaryUseCase(this.repository);

  Future<Either<Failure, DailySummary>> call() async {
    return await repository.getDailySummary();
  }
}
