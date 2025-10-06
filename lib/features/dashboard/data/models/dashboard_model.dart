import 'package:equatable/equatable.dart';
import 'package:health_tracker_app/shared/models/app_user.dart';
import '../../domain/entities/daily_summary.dart';

class DashboardModel extends Equatable {
  final DateTime date;
  final int steps;
  final double caloriesBurned;
  final double waterIntake;
  final int sleepHours;
  final AppUser user;

  const DashboardModel({
    required this.date,
    required this.steps,
    required this.caloriesBurned,
    required this.waterIntake,
    required this.sleepHours,
    required this.user,
  });

  DailySummary toEntity() => DailySummary(
    date: date,
    steps: steps,
    caloriesBurned: caloriesBurned,
    waterIntake: waterIntake,
    sleepHours: sleepHours,
    user: user,
  );

  factory DashboardModel.fromEntity(DailySummary entity) => DashboardModel(
    date: entity.date,
    steps: entity.steps,
    caloriesBurned: entity.caloriesBurned,
    waterIntake: entity.waterIntake,
    sleepHours: entity.sleepHours,
    user: entity.user,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'date': date.toIso8601String(),
    'steps': steps,
    'calories_burned': caloriesBurned,
    'water_intake': waterIntake,
    'sleep_hours': sleepHours,
  };

  factory DashboardModel.fromJson(Map<String, dynamic> json) => DashboardModel(
    date: DateTime.parse(json['date'] as String),
    steps: json['steps'] as int,
    caloriesBurned: (json['calories_burned'] as num).toDouble(),
    waterIntake: (json['water_intake'] as num).toDouble(),
    sleepHours: json['sleep_hours'] as int,
    user: AppUser.fromJson(
      json['user'] as Map<String, dynamic>,
    ), // Assume User JSON
  );

  @override
  List<Object?> get props => [
    date,
    steps,
    caloriesBurned,
    waterIntake,
    sleepHours,
    user,
  ];
}
