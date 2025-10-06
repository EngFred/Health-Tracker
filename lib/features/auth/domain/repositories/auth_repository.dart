import 'package:dartz/dartz.dart';
import 'package:health_tracker_app/core/error/failures.dart';
import 'package:health_tracker_app/shared/models/app_user.dart';

/// Abstract repository for auth operations. Injected via DI (Riverpod later).
abstract class AuthRepository {
  /// Signs in with email/password.
  Future<Either<Failure, AppUser>> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  /// Signs up a new user.
  Future<Either<Failure, AppUser>> signUpWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  });

  /// Signs in with Google (OAuth).
  Future<Either<Failure, AppUser>> signInWithGoogle();

  /// Gets current logged-in user (cached or remote).
  Future<Either<Failure, AppUser?>> getCurrentUser();

  /// Signs out, clears local cache.
  Future<Either<Failure, void>> signOut();

  /// Checks if user is authenticated.
  Future<bool> isAuthenticated();
}
