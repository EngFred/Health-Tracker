import 'package:equatable/equatable.dart';

/// Base failure for all app errors. Extends Equatable for clean comparisons.
abstract class Failure extends Equatable {
  @override
  List<Object?> get props => [];
}

/// Network-related failures (e.g., Firebase offline).
class NetworkFailure extends Failure {
  final String message;
  NetworkFailure(this.message);

  @override
  List<Object?> get props => [message];
}

/// Server/Auth failures (e.g., invalid credentials).
class ServerFailure extends Failure {
  final String message;
  ServerFailure(this.message);

  @override
  List<Object?> get props => [message];
}

/// Cache/Local storage failures (e.g., Hive init error).
class CacheFailure extends Failure {
  final String message;
  CacheFailure(this.message);

  @override
  List<Object?> get props => [message];
}

/// Validation failures (e.g., invalid user input).
class ValidationFailure extends Failure {
  final String message;
  ValidationFailure(this.message);

  @override
  List<Object?> get props => [message];
}
