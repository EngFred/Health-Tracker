import 'dart:isolate';
import 'package:flutter/foundation.dart';
import 'package:health_tracker_app/core/utils/logger.dart';

/// Runs heavy computation in isolate.
Future<T> computeSafely<T>(T Function(List args) computation, List args) async {
  try {
    return await compute(computation, args);
  } catch (e) {
    AppLogger.error('Isolate compute error: $e');
    rethrow;
  }
}

/// Spawns isolate for background task (e.g., periodic sync).
Future<Isolate?> spawnBackgroundIsolate(void Function(Null) entryPoint) async {
  try {
    return await Isolate.spawn(entryPoint, null);
  } catch (e) {
    AppLogger.error('Isolate spawn error: $e');
    return null;
  }
}

/// Static helper for calorie calculation (used in compute).
int calculateCalories(List args) {
  final steps = args[0] as int;
  final distance = args[1] as int;
  return (steps * 0.04 + distance * 50).round(); // Mock formula
}
