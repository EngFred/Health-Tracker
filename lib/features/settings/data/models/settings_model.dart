import 'package:equatable/equatable.dart';
import '../../domain/entities/app_settings.dart';

class SettingsModel extends Equatable {
  final bool darkMode;
  final bool notificationsEnabled;
  final bool offlineSyncEnabled;
  final String language;

  const SettingsModel({
    required this.darkMode,
    required this.notificationsEnabled,
    required this.offlineSyncEnabled,
    required this.language,
  });

  AppSettings toEntity() => AppSettings(
    darkMode: darkMode,
    notificationsEnabled: notificationsEnabled,
    offlineSyncEnabled: offlineSyncEnabled,
    language: language,
  );

  factory SettingsModel.fromEntity(AppSettings entity) => SettingsModel(
    darkMode: entity.darkMode,
    notificationsEnabled: entity.notificationsEnabled,
    offlineSyncEnabled: entity.offlineSyncEnabled,
    language: entity.language,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'dark_mode': darkMode,
    'notifications_enabled': notificationsEnabled,
    'offline_sync_enabled': offlineSyncEnabled,
    'language': language,
  };

  factory SettingsModel.fromJson(Map<String, dynamic> json) => SettingsModel(
    darkMode: json['dark_mode'] as bool? ?? false,
    notificationsEnabled: json['notifications_enabled'] as bool? ?? true,
    offlineSyncEnabled: json['offline_sync_enabled'] as bool? ?? true,
    language: json['language'] as String? ?? 'en',
  );

  @override
  List<Object?> get props => [
    darkMode,
    notificationsEnabled,
    offlineSyncEnabled,
    language,
  ];
}
