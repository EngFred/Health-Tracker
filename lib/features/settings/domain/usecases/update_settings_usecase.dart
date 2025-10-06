import 'package:dartz/dartz.dart';
import 'package:health_tracker_app/core/error/failures.dart';
import '../entities/app_settings.dart';
import '../repositories/settings_repository.dart';

class UpdateSettingsUseCase {
  final SettingsRepository repository;

  const UpdateSettingsUseCase(this.repository);

  Future<Either<Failure, AppSettings>> call(AppSettings settings) async {
    // Validation (e.g., language valid)
    if (settings.language.isEmpty) {
      return Left(ValidationFailure('Language cannot be empty'));
    }
    return await repository.updateSettings(settings);
  }
}
