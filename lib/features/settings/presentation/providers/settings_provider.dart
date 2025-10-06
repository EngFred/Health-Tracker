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

  SettingsNotifier(this._getSettings, this._updateSettings, this._exportData)
    : super(const SettingsState(settings: AppSettings())) {
    loadSettings();
  }

  Future<void> loadSettings() async {
    state = state.copyWith(isLoading: true);
    final result = await _getSettings();
    result.fold(
      (failure) => state = state.copyWith(error: failure.message),
      (settings) => state = state.copyWith(settings: settings),
    );
    state = state.copyWith(isLoading: false);
  }

  Future<void> updateDarkMode(bool enabled) async {
    final newSettings = state.settings.copyWith(darkMode: enabled);
    final result = await _updateSettings(newSettings);
    result.fold(
      (failure) => state = state.copyWith(error: failure.message),
      (updated) => state = state.copyWith(settings: updated),
    );
  }

  Future<void> toggleNotifications(bool enabled) async {
    final newSettings = state.settings.copyWith(notificationsEnabled: enabled);
    final result = await _updateSettings(newSettings);
    result.fold(
      (failure) => state = state.copyWith(error: failure.message),
      (updated) => state = state.copyWith(settings: updated),
    );

    // Schedule/cancel reminder
    if (enabled) {
      await _localNotifications.periodicallyShow(
        0, // ID
        'Drink Water!',
        'Time for hydration!',
        RepeatInterval.hourly,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'water_reminder',
            'Water Reminder',
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
      AppLogger.info('Water reminder scheduled');
    } else {
      await _localNotifications.cancel(0); // Cancel by ID
      AppLogger.info('Water reminder canceled');
    }
  }

  Future<void> exportData() async {
    state = state.copyWith(isLoading: true);
    final result = await _exportData();
    result.fold((failure) => state = state.copyWith(error: failure.message), (
      data,
    ) {
      // Share/export data (e.g., via share_plus package)
      AppLogger.info('Data exported: $data');
    });
    state = state.copyWith(isLoading: false);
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
