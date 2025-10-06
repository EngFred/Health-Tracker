import 'dart:convert';
import 'package:health_tracker_app/core/constants/app_constants.dart';
import 'package:health_tracker_app/core/utils/logger.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/settings_model.dart';

class SettingsLocalDataSource {
  static const String _prefsKey = 'app_settings';
  Box? _box;
  SharedPreferences? _prefs;
  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) {
      AppLogger.info('SettingsLocalDataSource already initialized');
      return;
    }
    try {
      _box = await Hive.openBox(AppConstants.settingsBox);
      _prefs = await SharedPreferences.getInstance();
      _isInitialized = true;
      AppLogger.info('SettingsLocalDataSource initialized');
    } catch (e) {
      AppLogger.error('Settings init error: $e');
      rethrow;
    }
  }

  Future<SettingsModel> getSettings() async {
    if (!_isInitialized) {
      await init();
    }
    try {
      final prefsJson = _prefs?.getString(_prefsKey);
      if (prefsJson != null && prefsJson.isNotEmpty) {
        try {
          final jsonMap = Map<String, dynamic>.from(
            json.decode(prefsJson) as Map,
          );
          return SettingsModel.fromJson(jsonMap);
        } catch (parseE) {
          AppLogger.warning('Invalid settings JSON, using defaults: $parseE');
        }
      }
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
    if (!_isInitialized) {
      await init();
    }
    try {
      final settingsMap = settings.toJson();
      final jsonString = json.encode(settingsMap);
      await _prefs?.setString(_prefsKey, jsonString);
      await _box?.put('settings', settingsMap);
      AppLogger.info('Settings updated: darkMode=${settings.darkMode}');
      return settings;
    } catch (e) {
      AppLogger.error('Update settings error: $e');
      rethrow;
    }
  }

  Future<String> exportData() async {
    if (!_isInitialized) {
      await init();
    }
    try {
      final authBox = await Hive.openBox(AppConstants.authBox);
      final logsBox = await Hive.openBox(AppConstants.dailyLogsBox);

      final settingsJson = (await getSettings()).toJson();
      final exportJson = <String, dynamic>{
        'settings': settingsJson,
        'auth': authBox.get('current_user'),
        'logs': logsBox.toMap(),
        'exportTimestamp': DateTime.now().toIso8601String(),
      };
      final jsonString = json.encode(exportJson);
      return jsonString;
    } catch (e) {
      AppLogger.error('Export error: $e');
      rethrow;
    }
  }

  Future<void> dispose() async {
    await _box?.close();
    _isInitialized = false;
  }
}
