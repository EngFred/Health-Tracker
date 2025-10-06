import 'package:dartz/dartz.dart';
import 'package:health_tracker_app/core/error/failures.dart';
import '../repositories/settings_repository.dart';

class ExportDataUseCase {
  final SettingsRepository repository;

  const ExportDataUseCase(this.repository);

  Future<Either<Failure, String>> call() async {
    return await repository.exportData();
  }
}
