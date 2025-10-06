/// App-wide constants for strings, keys, and configs.
class AppConstants {
  // App metadata
  static const String appName = 'Health Tracker';
  static const String appVersion = '1.0.0';

  // Firebase collections (Firestore paths)
  static const String usersCollection = 'users';
  static const String dailyLogsCollection = 'daily_logs';

  // Local storage (Hive) box names
  static const String authBox = 'auth_box';
  static const String offlineQueueBox = 'offline_queue_box';

  // Health metrics defaults
  static const int defaultStepGoal = 10000;
  static const double defaultWaterGoal = 2.0; // Liters

  // Animation durations (for custom transitions)
  static const Duration fastAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);

  // Privacy/Compliance
  static const String privacyPolicyUrl = '';
}
