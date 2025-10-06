import 'package:equatable/equatable.dart';

class Workout extends Equatable {
  final String id;
  final String type; // e.g., 'running', 'yoga'
  final Duration duration;
  final double distance; // km
  final int caloriesBurned;
  final DateTime startTime;
  final DateTime? endTime;

  const Workout({
    required this.id,
    required this.type,
    required this.duration,
    required this.distance,
    required this.caloriesBurned,
    required this.startTime,
    this.endTime,
  });

  bool get isCompleted => endTime != null;

  Workout copyWith({
    String? id,
    String? type,
    Duration? duration,
    double? distance,
    int? caloriesBurned,
    DateTime? startTime,
    DateTime? endTime,
  }) {
    return Workout(
      id: id ?? this.id,
      type: type ?? this.type,
      duration: duration ?? this.duration,
      distance: distance ?? this.distance,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
    );
  }

  @override
  List<Object?> get props => [
    id,
    type,
    duration,
    distance,
    caloriesBurned,
    startTime,
    endTime,
  ];
}
