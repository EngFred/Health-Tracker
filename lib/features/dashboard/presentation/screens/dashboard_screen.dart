import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health_tracker_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:health_tracker_app/features/dashboard/presentation/widgets/progress_card.dart';
import 'package:health_tracker_app/features/dashboard/presentation/widgets/steps_chart.dart';
import '../providers/dashboard_providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dashboardNotifierProvider);
    final user = ref.watch(authUserProvider);

    if (state.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(dashboardNotifierProvider.notifier).loadData(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              // Welcome banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).primaryColor,
                      Theme.of(context).primaryColor.withOpacity(0.8),
                    ],
                  ),
                ),
                child: Text(
                  'Welcome, ${user?.displayName ?? user?.email ?? 'User'}!',
                  style: const TextStyle(color: Colors.white, fontSize: 24),
                ),
              ),
              if (state.error != null) ...[
                ListTile(
                  title: Text(state.error!),
                  leading: const Icon(Icons.error, color: Colors.red),
                ),
              ],
              // Today's summary cards
              if (state.dailySummary != null) ...[
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: ProgressCard(
                          title: 'Steps',
                          progress: state.dailySummary!.stepProgress,
                          value: '${state.dailySummary!.steps}',
                          icon: Icons.directions_walk,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ProgressCard(
                          title: 'Calories',
                          progress: (state.dailySummary!.caloriesBurned / 500)
                              .clamp(0.0, 1.0),
                          value:
                              '${state.dailySummary!.caloriesBurned.toStringAsFixed(0)}',
                          icon: Icons.local_fire_department,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: ProgressCard(
                          title: 'Water',
                          progress: state.dailySummary!.waterProgress,
                          value: '${state.dailySummary!.waterIntake}L',
                          icon: Icons.water_drop,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ProgressCard(
                          title: 'Sleep',
                          progress: (state.dailySummary!.sleepHours / 8).clamp(
                            0.0,
                            1.0,
                          ),
                          value: '${state.dailySummary!.sleepHours}h',
                          icon: Icons.bedtime,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              // Historical chart
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Weekly Steps',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              StepsChart(summaries: state.historicalSummaries),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
