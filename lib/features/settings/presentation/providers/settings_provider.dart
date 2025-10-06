import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:health_tracker_app/core/utils/logger.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../data/datasources/settings_local_data_source.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../domain/usecases/get_settings_usecase.dart';
import '../../domain/usecases/update_settings_usecase.dart';
import '../../domain/usecases/export_data_usecase.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/entities/app_settings.dart';

// Datasources (will be overridden in main.dart)
final settingsLocalDataSourceProvider = Provider<SettingsLocalDataSource>(
  (ref) => SettingsLocalDataSource(),
);

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final local = ref.watch(settingsLocalDataSourceProvider);
  return SettingsRepositoryImpl(localDataSource: local);
});

final getSettingsUseCaseProvider = Provider<GetSettingsUseCase>(
  (ref) => GetSettingsUseCase(ref.watch(settingsRepositoryProvider)),
);
final updateSettingsUseCaseProvider = Provider<UpdateSettingsUseCase>(
  (ref) => UpdateSettingsUseCase(ref.watch(settingsRepositoryProvider)),
);
final exportDataUseCaseProvider = Provider<ExportDataUseCase>(
  (ref) => ExportDataUseCase(ref.watch(settingsRepositoryProvider)),
);

// State notifier
class SettingsState extends Equatable {
  final AppSettings settings;
  final bool isLoading;
  final String? error;

  const SettingsState({
    required this.settings,
    this.isLoading = false,
    this.error,
  });

  SettingsState copyWith({
    AppSettings? settings,
    bool? isLoading,
    String? error,
  }) {
    return SettingsState(
      settings: settings ?? this.settings,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [settings, isLoading, error];
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  final GetSettingsUseCase _getSettings;
  final UpdateSettingsUseCase _updateSettings;
  final ExportDataUseCase _exportData;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin(); // Scoped instance

  SettingsNotifier(
    this._getSettings,
    this._updateSettings,
    this._exportData,
  ) : super(const SettingsState(settings: AppSettings(
    darkMode: false,
    notificationsEnabled: true,
    offlineSyncEnabled: true,
    language: 'en',
  ))) {
    loadSettings();
  }

  Future<void> loadSettings() async {
    try {
      state = state.copyWith(isLoading: true);
      final result = await _getSettings();
      result.fold(
        (failure) {
          AppLogger.warning('Load settings failed: ${failure.message}');
          state = state.copyWith(error: failure.message);
        },
        (settings) {
          state = state.copyWith(settings: settings, error: null);
          AppLogger.info('Settings loaded: darkMode=${settings.darkMode}');
        },
      );
    } catch (e) {
      AppLogger.error('Unexpected load settings error: $e');
      state = state.copyWith(error: e.toString());
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> updateDarkMode(bool enabled) async {
    try {
      final newSettings = state.settings.copyWith(darkMode: enabled);
      final result = await _updateSettings(newSettings);
      result.fold(
        (failure) => state = state.copyWith(error: failure.message),
        (updated) => state = state.copyWith(settings: updated, error: null),
      );
    } catch (e) {
      AppLogger.error('Update dark mode error: $e');
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> toggleNotifications(bool enabled) async {
    try {
      final newSettings = state.settings.copyWith(notificationsEnabled: enabled);
      final result = await _updateSettings(newSettings);
      result.fold(
        (failure) => state = state.copyWith(error: failure.message),
        (updated) => state = state.copyWith(settings: updated, error: null),
      );

      // Handle notifications (ensure plugin initialized)
      if (enabled) {
        await _localNotifications.periodicallyShow(
          0, // ID
          'Health Reminder',
          'Time to track your activity!',
          RepeatInterval.hourly,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'health_reminder',
              'Health Tracker Reminders',
              importance: Importance.low,
              priority: Priority.low,
            ),
            iOS: DarwinNotificationDetails(
              presentAlert: true,
              presentBadge: true,
              presentSound: true,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
        AppLogger.info('Health reminder scheduled');
      } else {
        await _localNotifications.cancel(0); // Cancel by ID
        AppLogger.info('Health reminder canceled');
      }
    } catch (e) {
      AppLogger.error('Toggle notifications error: $e');
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> exportData() async {
    try {
      state = state.copyWith(isLoading: true);
      final result = await _exportData();
      result.fold(
        (failure) => state = state.copyWith(error: failure.message),
        (data) {
          AppLogger.info('Data exported successfully');
          // In prod: Use share_plus to share 'data'
          // e.g., Share.share('Health Data Export:\n$data');
        },
      );
    } catch (e) {
      AppLogger.error('Export data error: $e');
      state = state.copyWith(error: e.toString());
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }
}

final settingsNotifierProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  final getSettings = ref.watch(getSettingsUseCaseProvider);
  final updateSettings = ref.watch(updateSettingsUseCaseProvider);
  final exportData = ref.watch(exportDataUseCaseProvider);
  return SettingsNotifier(getSettings, updateSettings, exportData);
});

// Theme provider (reacts to settings)
final themeProvider = Provider<ThemeMode>((ref) {
  final settings = ref.watch(settingsNotifierProvider).settings;
  return settings.darkMode ? ThemeMode.dark : ThemeMode.light;
});