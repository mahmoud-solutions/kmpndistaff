import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'failures.dart';

/// Turns anything thrown by a backend call into a [Failure].
///
/// - RPC errors (`PostgrestException`): `code` is the SQLSTATE and `message`
///   the machine code, e.g. `42501` + `forbidden`.
/// - Edge Function errors (`FunctionException`): `details` is the envelope
///   `{data, error: {code, message, …}, meta}`.
Failure mapExceptionToFailure(Object error, StackTrace stackTrace) {
  final failure = switch (error) {
    PostgrestException() => _mapRpcError(error),
    FunctionException() => _mapEdgeFunctionError(error),
    AuthException() => UnauthenticatedFailure(message: error.message),
    SocketException() ||
    TimeoutException() ||
    HttpException() =>
      NetworkFailure(message: '$error'),
    FormatException() || TypeError() => ParsingFailure(message: '$error'),
    _ => UnknownFailure(message: '$error'),
  };
  if (kDebugMode) {
    debugPrint('Backend failure → ${failure.runtimeType}: ${failure.code}');
  }
  return failure;
}

Failure _mapRpcError(PostgrestException error) {
  final code = error.message;
  final detail = error.details?.toString();
  return switch (error.code) {
    '28000' => UnauthenticatedFailure(message: detail),
    '42501' => ForbiddenFailure(code: code, message: detail),
    'PT404' => NotFoundFailure(code: code, message: detail),
    '23514' ||
    '22023' ||
    '22P02' =>
      ValidationFailure(code: code, message: detail),
    'P0001' => BusinessRuleFailure(code: code, message: detail),
    'PT409' || '23505' => ConflictFailure(code: code, message: detail),
    _ => ServerFailure(code: code, message: detail),
  };
}

Failure _mapEdgeFunctionError(FunctionException error) {
  final details = error.details;
  final envelopeError = details is Map && details['error'] is Map
      ? details['error'] as Map
      : null;
  final code = envelopeError?['message']?.toString() ?? 'server';
  final detail = envelopeError?['detail']?.toString();
  final retryAfter = envelopeError?['retry_after_seconds'];
  final attemptsLeft = envelopeError?['attempts_left'];
  return switch (error.status) {
    401 => UnauthenticatedFailure(message: detail),
    403 => ForbiddenFailure(code: code, message: detail),
    404 => NotFoundFailure(code: code, message: detail),
    400 || 422 => ValidationFailure(
        code: code,
        message: detail,
        attemptsLeft: attemptsLeft is num ? attemptsLeft.toInt() : null,
      ),
    409 => ConflictFailure(code: code, message: detail),
    429 => RateLimitedFailure(
        code: code,
        message: detail,
        retryAfterSeconds: retryAfter is num ? retryAfter.toInt() : null,
      ),
    _ => ServerFailure(code: code, message: detail),
  };
}
