import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:health_tracker_app/features/dashboard/domain/entities/daily_summary.dart';

class StepsChart extends StatelessWidget {
  final List<DailySummary> summaries;

  const StepsChart({super.key, required this.summaries});

  @override
  Widget build(BuildContext context) {
    final spots = summaries.asMap().entries.map((entry) {
      final index = entry.key;
      final summary = entry.value;
      return FlSpot(index.toDouble(), summary.steps.toDouble());
    }).toList();

    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: Theme.of(context).primaryColor,
            ),
          ],
          titlesData: FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
        ),
      ),
    ).animate(effects: const [FadeEffect(delay: Duration(milliseconds: 200))]);
  }
}
