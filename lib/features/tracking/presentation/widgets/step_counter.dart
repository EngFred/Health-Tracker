import 'package:flutter/material.dart';

class StepCounter extends StatelessWidget {
  final int steps;
  final VoidCallback onStart;

  const StepCounter({super.key, required this.steps, required this.onStart});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Steps: $steps',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            ElevatedButton(
              onPressed: onStart,
              child: const Text('Start Tracking'),
            ),
          ],
        ),
      ),
    );
  }
}
