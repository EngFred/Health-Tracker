import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class ProgressCard extends StatelessWidget {
  final String title;
  final double progress;
  final String value;
  final IconData icon;

  const ProgressCard({
    super.key,
    required this.title,
    required this.progress,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icon, size: 40, color: Theme.of(context).primaryColor),
            const SizedBox(height: 8),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            LinearProgressIndicator(value: progress),
            Text(value),
          ],
        ),
      ),
    ).animate(effects: const [FadeEffect(), ScaleEffect()]);
  }
}
