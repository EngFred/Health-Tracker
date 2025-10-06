import 'package:equatable/equatable.dart';

class AppSettings extends Equatable {
  final bool darkMode;
  final bool notificationsEnabled;
  final bool offlineSyncEnabled;
  final String language; // e.g., 'en'

  const AppSettings({
    this.darkMode = false,
    this.notificationsEnabled = true,
    this.offlineSyncEnabled = true,
    this.language = 'en',
  });

  AppSettings copyWith({
    bool? darkMode,
    bool? notificationsEnabled,
    bool? offlineSyncEnabled,
    String? language,
  }) {
    return AppSettings(
      darkMode: darkMode ?? this.darkMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      offlineSyncEnabled: offlineSyncEnabled ?? this.offlineSyncEnabled,
      language: language ?? this.language,
    );
  }

  @override
  List<Object?> get props => [
    darkMode,
    notificationsEnabled,
    offlineSyncEnabled,
    language,
  ];
}
