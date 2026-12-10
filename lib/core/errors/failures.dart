import 'package:equatable/equatable.dart';

/// Every way a call to the backend can fail, as the app sees it.
///
/// [code] is the backend's machine code (`not_registered`, `wrong_code`,
/// `forbidden`, …) used to pick the message; [message] is for logs only.
sealed class Failure extends Equatable {
  const Failure({required this.code, this.message});

  final String code;
  final String? message;

  @override
  List<Object?> get props => [code, message];
}

/// No connection, or the request timed out.
final class NetworkFailure extends Failure {
  const NetworkFailure({super.code = 'network', super.message});
}

/// Not signed in, or the session expired.
final class UnauthenticatedFailure extends Failure {
  const UnauthenticatedFailure({super.code = 'unauthenticated', super.message});
}

/// Signed in, but not allowed (`42501` / HTTP 403).
final class ForbiddenFailure extends Failure {
  const ForbiddenFailure({super.code = 'forbidden', super.message});
}

/// The thing asked for does not exist, or may not be seen (`PT404`).
final class NotFoundFailure extends Failure {
  const NotFoundFailure({super.code = 'not_found', super.message});
}

/// Bad input (`23514` / HTTP 400).
final class ValidationFailure extends Failure {
  const ValidationFailure({
    required super.code,
    super.message,
    this.attemptsLeft,
  });

  /// Set by `auth-otp/verify` on `wrong_code`.
  final int? attemptsLeft;

  @override
  List<Object?> get props => [...super.props, attemptsLeft];
}

/// A business rule said no (`P0001`).
final class BusinessRuleFailure extends Failure {
  const BusinessRuleFailure({required super.code, super.message});
}

/// Someone changed it first, or it already exists (`PT409` / `23505`).
final class ConflictFailure extends Failure {
  const ConflictFailure({required super.code, super.message});
}

/// Too many tries (HTTP 429): wait [retryAfterSeconds] before trying again.
final class RateLimitedFailure extends Failure {
  const RateLimitedFailure({
    super.code = 'rate_limited',
    super.message,
    this.retryAfterSeconds,
  });

  final int? retryAfterSeconds;

  @override
  List<Object?> get props => [...super.props, retryAfterSeconds];
}

/// The server or one of its outside services failed, not the user.
final class ServerFailure extends Failure {
  const ServerFailure({super.code = 'server', super.message});
}

/// The answer did not have the expected shape.
final class ParsingFailure extends Failure {
  const ParsingFailure({super.code = 'parsing', super.message});
}

final class UnknownFailure extends Failure {
  const UnknownFailure({super.code = 'unknown', super.message});
}
