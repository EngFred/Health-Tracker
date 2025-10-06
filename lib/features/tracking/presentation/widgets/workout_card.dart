import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:health_tracker_app/core/utils/extensions.dart';
import '../../domain/entities/workout.dart';

class WorkoutCard extends StatelessWidget {
  final Workout workout;

  const WorkoutCard({super.key, required this.workout});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(
          Icons.fitness_center,
          color: workout.isCompleted ? Colors.green : Colors.grey,
        ),
        title: Text(workout.type.capitalize),
        subtitle: Text(
          '${workout.duration.inMinutes}m • ${workout.distance}km',
        ),
        trailing: Text('${workout.caloriesBurned} cal'),
      ),
    ).animate(effects: const [FadeEffect()]);
  }
}
