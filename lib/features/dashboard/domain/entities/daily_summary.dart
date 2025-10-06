import 'package:equatable/equatable.dart';
import 'package:health_tracker_app/shared/models/app_user.dart';

class DailySummary extends Equatable {
  final DateTime date;
  final int steps;
  final double caloriesBurned;
  final double waterIntake; // Liters
  final int sleepHours;
  final AppUser user; // Associated user

  const DailySummary({
    required this.date,
    required this.steps,
    required this.caloriesBurned,
    required this.waterIntake,
    required this.sleepHours,
    required this.user,
  });

  // Progress calculations (business logic)
  double get stepProgress =>
      (steps / 10000.0).clamp(0.0, 1.0); // Assume 10k goal
  double get waterProgress => (waterIntake / 2.0).clamp(0.0, 1.0); // 2L goal
  bool get isActiveDay => steps > 0 || caloriesBurned > 0;

  DailySummary copyWith({
    DateTime? date,
    int? steps,
    double? caloriesBurned,
    double? waterIntake,
    int? sleepHours,
    AppUser? user,
  }) {
    return DailySummary(
      date: date ?? this.date,
      steps: steps ?? this.steps,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      waterIntake: waterIntake ?? this.waterIntake,
      sleepHours: sleepHours ?? this.sleepHours,
      user: user ?? this.user,
    );
  }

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
