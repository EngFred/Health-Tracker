/// App-wide constants for strings, keys, and configs.
class AppConstants {
  static const String appName = 'Health Tracker';
  static const String appVersion = '1.0.0';

  static const String usersCollection = 'users';
  static const String dailyLogsCollection = 'daily_logs';

  static const String authBox = 'auth_box';
  static const String settingsBox = 'settings_box';
  static const String dailyLogsBox = 'daily_logs_box';
  static const String offlineQueueBox = 'offline_queue_box';

  static const int defaultStepGoal = 10000;
  static const double defaultWaterGoal = 2.0;

  static const Duration fastAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);

  static const String privacyPolicyUrl = '';
}
