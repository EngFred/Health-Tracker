import 'package:dartz/dartz.dart';
import 'package:health_tracker_app/core/error/failures.dart';
import 'package:health_tracker_app/core/utils/logger.dart';
import 'package:health_tracker_app/shared/models/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../datasources/auth_local_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  const AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, AppUser>> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final remoteUser = await remoteDataSource.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      await localDataSource.cacheUser(remoteUser);
      return Right(remoteUser.toEntity());
    } on ServerFailure catch (e) {
      return Left(e);
    } catch (e) {
      AppLogger.error('Unexpected sign in repo error: $e');
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AppUser>> signUpWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final remoteUser = await remoteDataSource.signUpWithEmailAndPassword(
        email: email,
        password: password,
        displayName: displayName,
      );
      await localDataSource.cacheUser(remoteUser);
      return Right(remoteUser.toEntity());
    } on ServerFailure catch (e) {
      return Left(e);
    } catch (e) {
      AppLogger.error('Unexpected sign up repo error: $e');
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AppUser>> signInWithGoogle() async {
    try {
      final remoteUser = await remoteDataSource.signInWithGoogle();
      await localDataSource.cacheUser(remoteUser);
      return Right(remoteUser.toEntity());
    } on ServerFailure catch (e) {
      return Left(e);
    } catch (e) {
      AppLogger.error('Unexpected Google sign in repo error: $e');
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AppUser?>> getCurrentUser() async {
    // Prioritize local for offline
    final localUser = localDataSource.getCachedUser();
    if (localUser != null) {
      try {
        final remoteUser = await remoteDataSource.getCurrentUser();
        if (remoteUser != null) {
          await localDataSource.cacheUser(remoteUser); // Sync
          return Right(remoteUser.toEntity());
        }
        AppLogger.info('Using cached user (remote unavailable)');
        return Right(localUser.toEntity());
      } catch (e) {
        AppLogger.warning('Remote sync failed, using local: $e');
        return Right(localUser.toEntity());
      }
    }

    // No local, try remote
    try {
      final remoteUser = await remoteDataSource.getCurrentUser();
      if (remoteUser != null) {
        await localDataSource.cacheUser(remoteUser);
      }
      return Right(remoteUser?.toEntity());
    } on ServerFailure catch (e) {
      return Left(e);
    } catch (e) {
      AppLogger.error('Unexpected getCurrentUser error: $e');
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await remoteDataSource.signOut();
      await localDataSource.clearCachedUser();
      return const Right(null);
    } on ServerFailure catch (e) {
      return Left(e);
    } catch (e) {
      AppLogger.error('Unexpected sign out repo error: $e');
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<bool> isAuthenticated() async {
    final result = await getCurrentUser();
    return result.fold((_) => false, (user) => user != null);
  }
}