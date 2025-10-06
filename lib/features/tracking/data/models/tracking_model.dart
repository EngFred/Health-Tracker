import 'package:equatable/equatable.dart';
import '../../domain/entities/workout.dart';

class TrackingModel extends Equatable {
  final String id;
  final String type;
  final Duration duration;
  final double distance;
  final int caloriesBurned;
  final DateTime startTime;
  final DateTime? endTime;

  const TrackingModel({
    required this.id,
    required this.type,
    required this.duration,
    required this.distance,
    required this.caloriesBurned,
    required this.startTime,
    this.endTime,
  });

  Workout toEntity() => Workout(
    id: id,
    type: type,
    duration: duration,
    distance: distance,
    caloriesBurned: caloriesBurned,
    startTime: startTime,
    endTime: endTime,
  );

  factory TrackingModel.fromEntity(Workout entity) => TrackingModel(
    id: entity.id,
    type: entity.type,
    duration: entity.duration,
    distance: entity.distance,
    caloriesBurned: entity.caloriesBurned,
    startTime: entity.startTime,
    endTime: entity.endTime,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'type': type,
    'duration': duration.inSeconds,
    'distance': distance,
    'calories_burned': caloriesBurned,
    'start_time': startTime.toIso8601String(),
    'end_time': endTime?.toIso8601String(),
  };

  factory TrackingModel.fromJson(Map<String, dynamic> json) => TrackingModel(
    id: json['id'] as String,
    type: json['type'] as String,
    duration: Duration(seconds: json['duration'] as int),
    distance: (json['distance'] as num).toDouble(),
    caloriesBurned: json['calories_burned'] as int,
    startTime: DateTime.parse(json['start_time'] as String),
    endTime: json['end_time'] != null
        ? DateTime.parse(json['end_time'] as String)
        : null,
  );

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
