import 'package:equatable/equatable.dart';

/// Base failure for all app errors. Extends Equatable for clean comparisons.
abstract class Failure extends Equatable {
  String get message; // Abstract getter for polymorphic access

  @override
  List<Object?> get props => [message];
}

/// Network-related failures (e.g., Firebase offline).
class NetworkFailure extends Failure {
  final String _message;
  NetworkFailure(this._message);

  @override
  String get message => _message;

  @override
  List<Object?> get props => [message];
}

/// Server/Auth failures (e.g., invalid credentials).
class ServerFailure extends Failure {
  final String _message;
  ServerFailure(this._message);

  @override
  String get message => _message; // Forward

  @override
  List<Object?> get props => [message];
}

/// Cache/Local storage failures (e.g., Hive init error).
class CacheFailure extends Failure {
  final String _message; // Renamed field
  CacheFailure(this._message);

  @override
  String get message => _message; // Forward

  @override
  List<Object?> get props => [message];
}

/// Validation failures (e.g., invalid user input).
class ValidationFailure extends Failure {
  final String _message; // Renamed field
  ValidationFailure(this._message);

  @override
  String get message => _message; // Forward

  @override
  List<Object?> get props => [message];
}
