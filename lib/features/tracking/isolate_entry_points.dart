import 'dart:isolate';
import 'package:health_tracker_app/core/utils/logger.dart';
import 'package:pedometer/pedometer.dart';

// Receive port for main-isolate communication
ReceivePort? _receivePort;

// Entry point for isolate
void backgroundStepIsolate(SendPort sendPort) {
  _receivePort = ReceivePort();
  sendPort.send('Isolate started');

  // Listen to pedometer in isolate
  Stream<StepCount> stepCountStream = Pedometer.stepCountStream;
  stepCountStream.listen(
    (event) {
      // Process in isolate (e.g., queue for sync)
      final steps = event.steps;
      AppLogger.info('Isolate steps: $steps'); // Log
      // Send to main: sendPort.send({'steps': steps});
      // Sync every 100 steps or timer
      if (steps % 100 == 0) {
        // Compute totals here (use compute if nested heavy)
        AppLogger.info('Syncing $steps steps');
      }
    },
    onError: (error) {
      sendPort.send('Isolate error: $error');
    },
  );

  // Listen for main messages
  _receivePort!.listen((message) {
    if (message == 'stop') {
      Isolate.current.kill();
    }
  });

  sendPort.send(_receivePort!.sendPort);
}
