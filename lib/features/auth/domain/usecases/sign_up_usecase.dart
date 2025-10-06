import 'package:dartz/dartz.dart';
import 'package:health_tracker_app/core/error/failures.dart';
import 'package:health_tracker_app/core/utils/extensions.dart';
import 'package:health_tracker_app/shared/models/app_user.dart';
import '../repositories/auth_repository.dart';

class SignUpUseCase {
  final AuthRepository repository;

  const SignUpUseCase(this.repository);

  Future<Either<Failure, AppUser>> call({
    required String email,
    required String password,
    String? displayName,
  }) async {
    // Validation (similar to signIn, plus displayName optional)
    if (email.isEmpty || password.isEmpty) {
      return Left(ValidationFailure('Email and password cannot be empty'));
    }
    if (!email.isValidEmail) {
      return Left(ValidationFailure('Invalid email format'));
    }
    if (password.length < 6) {
      return Left(ValidationFailure('Password must be at least 6 characters'));
    }

    return await repository.signUpWithEmailAndPassword(
      email: email,
      password: password,
      displayName: displayName,
    );
  }
}
