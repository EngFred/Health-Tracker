import 'package:dartz/dartz.dart';
import 'package:health_tracker_app/core/error/failures.dart';
import 'package:health_tracker_app/core/utils/extensions.dart';
import 'package:health_tracker_app/shared/models/app_user.dart';
import '../repositories/auth_repository.dart';

/// UseCase for signing in with email/password.
/// Validates inputs, calls repo, returns User or Failure.
class SignInUseCase {
  final AuthRepository repository;

  const SignInUseCase(this.repository);

  Future<Either<Failure, AppUser>> call({
    required String email,
    required String password,
  }) async {
    // Business validation (domain rules)
    if (email.isEmpty || password.isEmpty) {
      return Left(ValidationFailure('Email and password cannot be empty'));
    }
    if (!email.isValidEmail) {
      // Using core extension
      return Left(ValidationFailure('Invalid email format'));
    }
    if (password.length < 6) {
      return Left(ValidationFailure('Password must be at least 6 characters'));
    }

    // Delegate to repo
    return await repository.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }
}
