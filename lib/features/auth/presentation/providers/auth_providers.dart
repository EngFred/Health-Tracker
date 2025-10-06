import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:health_tracker_app/core/utils/logger.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/datasources/auth_local_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/usecases/sign_in_usecase.dart';
import '../../domain/usecases/sign_up_usecase.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/sign_out_usecase.dart';
import '../../domain/repositories/auth_repository.dart';
import 'package:health_tracker_app/shared/models/app_user.dart';

// Datasources (will be overridden in main.dart)
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>(
  (ref) => AuthRemoteDataSource(),
);
final authLocalDataSourceProvider = Provider<AuthLocalDataSource>(
  (ref) => AuthLocalDataSource(),
);

// Repo
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final remote = ref.watch(authRemoteDataSourceProvider);
  final local = ref.watch(authLocalDataSourceProvider);
  return AuthRepositoryImpl(remoteDataSource: remote, localDataSource: local);
});

// UseCases
final signInUseCaseProvider = Provider<SignInUseCase>(
  (ref) => SignInUseCase(ref.watch(authRepositoryProvider)),
);
final signUpUseCaseProvider = Provider<SignUpUseCase>(
  (ref) => SignUpUseCase(ref.watch(authRepositoryProvider)),
);
final getCurrentUserUseCaseProvider = Provider<GetCurrentUserUseCase>(
  (ref) => GetCurrentUserUseCase(ref.watch(authRepositoryProvider)),
);
final signOutUseCaseProvider = Provider<SignOutUseCase>(
  (ref) => SignOutUseCase(ref.watch(authRepositoryProvider)),
);

// State
class AuthState extends Equatable {
  final AppUser? user;
  final bool isLoading;
  final String? error;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.error,
  });

  AuthState copyWith({
    AppUser? user,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [user, isLoading, error];
}

class AuthNotifier extends StateNotifier<AuthState> {
  final GetCurrentUserUseCase _getCurrentUser;
  final SignInUseCase _signIn;
  final SignUpUseCase _signUp;
  final SignOutUseCase _signOut;

  AuthNotifier(
    this._getCurrentUser,
    this._signIn,
    this._signUp,
    this._signOut,
  ) : super(const AuthState()) {
    _loadInitialUser();
  }

  Future<void> _loadInitialUser() async {
    try {
      state = state.copyWith(isLoading: true);
      final result = await _getCurrentUser();
      result.fold(
        (failure) {
          AppLogger.warning('Initial user load failed: ${failure.message}');
          state = state.copyWith(error: failure.message);
        },
        (user) {
          state = state.copyWith(user: user, error: null);
          AppLogger.info('Initial user loaded: ${user?.id}');
        },
      );
    } catch (e) {
      AppLogger.error('Unexpected error in _loadInitialUser: $e');
      state = state.copyWith(error: e.toString());
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final result = await _signIn(email: email, password: password);
      result.fold(
        (failure) => state = state.copyWith(error: failure.message),
        (user) {
          state = state.copyWith(user: user, error: null);
          AppLogger.info('Sign in successful: ${user.id}');
        },
      );
    } catch (e) {
      AppLogger.error('Unexpected sign in error: $e');
      state = state.copyWith(error: e.toString());
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final result = await _signUp(
        email: email,
        password: password,
        displayName: displayName,
      );
      result.fold(
        (failure) => state = state.copyWith(error: failure.message),
        (user) {
          state = state.copyWith(user: user, error: null);
          AppLogger.info('Sign up successful: ${user.id}');
        },
      );
    } catch (e) {
      AppLogger.error('Unexpected sign up error: $e');
      state = state.copyWith(error: e.toString());
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> signOut() async {
    try {
      state = state.copyWith(isLoading: true);
      final result = await _signOut();
      result.fold(
        (failure) {
          AppLogger.error('Sign out failed: ${failure.message}');
          // Don't change state on failure, let user retry
        },
        (_) {
          state = state.copyWith(user: null, error: null);
          AppLogger.info('Sign out successful');
        },
      );
    } catch (e) {
      AppLogger.error('Unexpected sign out error: $e');
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }
}

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final getCurrentUser = ref.watch(getCurrentUserUseCaseProvider);
  final signIn = ref.watch(signInUseCaseProvider);
  final signUp = ref.watch(signUpUseCaseProvider);
  final signOut = ref.watch(signOutUseCaseProvider);
  return AuthNotifier(getCurrentUser, signIn, signUp, signOut);
});

final authUserProvider = Provider<AppUser?>((ref) {
  return ref.watch(authNotifierProvider).user;
});