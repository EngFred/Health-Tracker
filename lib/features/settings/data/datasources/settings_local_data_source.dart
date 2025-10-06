import 'package:health_tracker_app/core/constants/app_constants.dart';
import 'package:health_tracker_app/core/utils/logger.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/settings_model.dart';

class SettingsLocalDataSource {
  static const String _prefsKey = 'app_settings';
  late Box _box;
  late SharedPreferences _prefs;

  Future<void> init() async {
    _box = await Hive.openBox(AppConstants.authBox); // Reuse or new
    _prefs = await SharedPreferences.getInstance();
  }

  Future<SettingsModel> getSettings() async {
    try {
      final prefsJson = _prefs.getString(_prefsKey);
      if (prefsJson != null) {
        return SettingsModel.fromJson(
          Map<String, dynamic>.from(prefsJson as Map),
        );
      }
      // Default
      final defaultSettings = const SettingsModel(
        darkMode: false,
        notificationsEnabled: true,
        offlineSyncEnabled: true,
        language: 'en',
      );
      await updateSettings(defaultSettings);
      return defaultSettings;
    } catch (e) {
      AppLogger.error('Get settings error: $e');
      rethrow;
    }
  }

  Future<SettingsModel> updateSettings(SettingsModel settings) async {
    try {
      final json = settings.toJson();
      await _prefs.setString(
        _prefsKey,
        json.toString(),
      ); // Simple string for prefs
      await _box.put('settings', json); // Backup in Hive
      AppLogger.info('Settings updated');
      return settings;
    } catch (e) {
      AppLogger.error('Update settings error: $e');
      rethrow;
    }
  }

  Future<String> exportData() async {
    try {
      // Mock export: JSON of all Hive boxes (auth, logs)
      final authData = _box.get('current_user');
      final logsData = await Hive.openBox(
        AppConstants.dailyLogsCollection,
      ).then((box) => box.toMap());
      final exportJson = <String, dynamic>{
        'settings': await getSettings(),
        'auth': authData,
        'logs': logsData,
      };
      return exportJson.toString(); // Or write to file/share
    } catch (e) {
      AppLogger.error('Export error: $e');
      rethrow;
    }
  }
}
