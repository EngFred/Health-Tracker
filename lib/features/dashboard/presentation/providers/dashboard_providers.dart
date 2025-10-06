import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:health_tracker_app/features/dashboard/domain/entities/daily_summary.dart';
import '../../data/datasources/dashboard_remote_data_source.dart';
import '../../data/datasources/dashboard_local_data_source.dart';
import '../../data/repositories/dashboard_repository_impl.dart';
import '../../domain/usecases/get_daily_summary_usecase.dart';
import '../../domain/usecases/get_historical_summaries_usecase.dart';
import '../../domain/repositories/dashboard_repository.dart';

final dashboardRemoteDataSourceProvider = Provider<DashboardRemoteDataSource>(
  (ref) => DashboardRemoteDataSource(),
);
final dashboardLocalDataSourceProvider = Provider<DashboardLocalDataSource>(
  (ref) => DashboardLocalDataSource(),
);

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  final remote = ref.watch(dashboardRemoteDataSourceProvider);
  final local = ref.watch(dashboardLocalDataSourceProvider);
  return DashboardRepositoryImpl(
    remoteDataSource: remote,
    localDataSource: local,
  );
});

final getDailySummaryUseCaseProvider = Provider<GetDailySummaryUseCase>(
  (ref) => GetDailySummaryUseCase(ref.watch(dashboardRepositoryProvider)),
);
final getHistoricalSummariesUseCaseProvider =
    Provider<GetHistoricalSummariesUseCase>(
      (ref) =>
          GetHistoricalSummariesUseCase(ref.watch(dashboardRepositoryProvider)),
    );

// State notifier for dashboard
class DashboardState extends Equatable {
  final DailySummary? dailySummary;
  final List<DailySummary> historicalSummaries;
  final bool isLoading;
  final String? error;

  const DashboardState({
    this.dailySummary,
    this.historicalSummaries = const [],
    this.isLoading = false,
    this.error,
  });

  DashboardState copyWith({
    DailySummary? dailySummary,
    List<DailySummary>? historicalSummaries,
    bool? isLoading,
    String? error,
  }) {
    return DashboardState(
      dailySummary: dailySummary ?? this.dailySummary,
      historicalSummaries: historicalSummaries ?? this.historicalSummaries,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [
    dailySummary,
    historicalSummaries,
    isLoading,
    error,
  ];
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  final GetDailySummaryUseCase _getDailySummary;
  final GetHistoricalSummariesUseCase _getHistoricalSummaries;

  DashboardNotifier(this._getDailySummary, this._getHistoricalSummaries)
    : super(const DashboardState()) {
    loadData();
  }

  Future<void> loadData() async {
    state = state.copyWith(isLoading: true, error: null);
    final dailyResult = await _getDailySummary();
    dailyResult.fold(
      (failure) => state = state.copyWith(error: failure.message),
      (summary) => state = state.copyWith(dailySummary: summary),
    );

    final historicalResult = await _getHistoricalSummaries(days: 7);
    historicalResult.fold(
      (failure) => state = state.copyWith(error: failure.message),
      (summaries) => state = state.copyWith(historicalSummaries: summaries),
    );
    state = state.copyWith(isLoading: false);
  }
}

final dashboardNotifierProvider =
    StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
      final getDaily = ref.watch(getDailySummaryUseCaseProvider);
      final getHistorical = ref.watch(getHistoricalSummariesUseCaseProvider);
      return DashboardNotifier(getDaily, getHistorical);
    });

final dailySummaryProvider = Provider<DailySummary?>(
  (ref) => ref.watch(dashboardNotifierProvider).dailySummary,
);
final historicalSummariesProvider = Provider<List<DailySummary>>(
  (ref) => ref.watch(dashboardNotifierProvider).historicalSummaries,
);
