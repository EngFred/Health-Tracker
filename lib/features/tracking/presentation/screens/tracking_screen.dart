import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health_tracker_app/features/tracking/presentation/widgets/step_counter.dart';
import 'package:health_tracker_app/features/tracking/presentation/widgets/workout_card.dart';
import '../providers/tracking_providers.dart';

class TrackingScreen extends ConsumerWidget {
  const TrackingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stepsAsync = ref.watch(stepStreamProvider);
    final workoutsAsync = ref.watch(recentWorkoutsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Tracking')),
      body: stepsAsync.when(
        data: (steps) => RefreshIndicator(
          onRefresh: () => ref.refresh(recentWorkoutsProvider.future),
          child: ListView(
            children: [
              StepCounter(
                steps: steps,
                onStart: () {
                  ref.read(spawnIsolateProvider); // Spawn background isolate
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Background tracking started'),
                    ),
                  );
                },
              ), // Hook pedometer start with isolate
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Recent Workouts',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              workoutsAsync.when(
                data: (workouts) => ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: workouts.length,
                  itemBuilder: (context, index) =>
                      WorkoutCard(workout: workouts[index]),
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(child: Text('Error: $error')),
              ),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Stream error: $error')),
      ),
    );
  }
}
