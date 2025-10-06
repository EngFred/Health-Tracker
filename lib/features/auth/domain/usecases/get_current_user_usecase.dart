import 'package:dartz/dartz.dart';
import 'package:health_tracker_app/core/error/failures.dart';
import 'package:health_tracker_app/shared/models/app_user.dart';
import '../repositories/auth_repository.dart';

class GetCurrentUserUseCase {
  final AuthRepository repository;

  const GetCurrentUserUseCase(this.repository);

  Future<Either<Failure, AppUser?>> call() async {
    return await repository.getCurrentUser();
  }
}
