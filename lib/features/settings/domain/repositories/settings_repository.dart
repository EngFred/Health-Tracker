import 'package:dartz/dartz.dart';
import 'package:health_tracker_app/core/error/failures.dart';
import '../entities/app_settings.dart';

abstract class SettingsRepository {
  /// Gets current settings.
  Future<Either<Failure, AppSettings>> getSettings();

  /// Updates settings (e.g., toggle dark mode).
  Future<Either<Failure, AppSettings>> updateSettings(AppSettings settings);

  /// Exports data (e.g., JSON backup).
  Future<Either<Failure, String>> exportData();
}
