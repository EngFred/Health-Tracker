import 'package:dartz/dartz.dart';
import 'package:health_tracker_app/core/error/failures.dart';
import '../entities/daily_summary.dart';

abstract class DashboardRepository {
  /// Gets today's summary (or latest).
  Future<Either<Failure, DailySummary>> getDailySummary();

  /// Fetches historical summaries (e.g., last 7 days).
  Future<Either<Failure, List<DailySummary>>> getHistoricalSummaries({
    int days = 7,
  });
}
