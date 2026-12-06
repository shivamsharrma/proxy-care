/// Failures: expected, recoverable outcomes that repositories and use cases
/// return inside a `Result` and presentation turns into user-facing states.
///
/// `ErrorMapper` creates them from Dio errors and HTTP responses; when the
/// backend sent an [ApiError], the failure keeps it as [AppFailure.apiError].
///
/// Pure Dart. [AppFailure.message] and `cause` are for developers and logs;
/// `apiError.message` is the backend's text for the user. Failures implement
/// [Exception] so `AsyncValue.error` can carry them (see `Result.getOrThrow`).
library;

import '../api/api_error.dart';
import '../api/api_error_code.dart';

sealed class AppFailure implements Exception {
  const AppFailure(this.message, {this.apiError, this.cause});

  final String message;

  /// null when the failure did not come from one (offline, timeout, cancelled, an unreadable response).
  final ApiError? apiError;

  final Object? cause;

  String? get code => apiError?.code;

  ApiErrorCode? get apiErrorCode => apiError?.apiErrorCode;

  String? get traceId => apiError?.meta.traceId;

  bool get isRetryable => false;

  @override
  String toString() {
    final backendCode = code == null ? '' : ' [$code]';
    return '$runtimeType$backendCode: $message';
  }
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure({String message = 'The server could not be reached.', super.cause}) : isTimeout = false, super(message);

  const NetworkFailure.timeout({super.apiError, super.cause}) : isTimeout = true, super('The request timed out.');

  final bool isTimeout;

  @override
  bool get isRetryable => true;
}

final class UnauthorizedFailure extends AppFailure {
  const UnauthorizedFailure({super.apiError, super.cause}) : super('Authentication is required.');
}

final class ForbiddenFailure extends AppFailure {
  const ForbiddenFailure({super.apiError, super.cause}) : super('The action is not allowed.');
}

final class NotFoundFailure extends AppFailure {
  const NotFoundFailure({super.apiError, super.cause}) : super('The resource was not found.');
}

final class ValidationFailure extends AppFailure {
  const ValidationFailure({super.apiError, super.cause}) : super('The request was invalid.');

  /// Field name (a property path such as `patient.age`) to the backend's
  /// message; empty when the error is about the whole request.
  Map<String, String> get fieldErrors => apiError?.fieldErrors ?? const {};

  bool hasErrorFor(String field) => fieldErrors.containsKey(field);
}

final class ServerFailure extends AppFailure {
  const ServerFailure({this.statusCode, super.apiError, super.cause}) : super('The server failed to handle the request.');

  const ServerFailure.invalidResponse({this.statusCode, super.cause}) : super('The server response could not be read.');

  /// HTTP status, when the error came from a response.
  final int? statusCode;

  @override
  bool get isRetryable => statusCode != null && statusCode! >= 500;
}

final class ConflictFailure extends AppFailure {
  const ConflictFailure({super.apiError, super.cause}) : super('The data changed or already exists.');

  @override
  bool get isRetryable => true;
}

final class BusinessRuleFailure extends AppFailure {
  const BusinessRuleFailure({super.apiError, super.cause}) : super('A business rule refused the action.');
}

final class RateLimitedFailure extends AppFailure {
  const RateLimitedFailure({super.apiError, super.cause}) : super('Too many requests.');

  @override
  bool get isRetryable => true;
}

final class ServiceUnavailableFailure extends AppFailure {
  const ServiceUnavailableFailure({super.apiError, super.cause}) : super('The service is unavailable.');

  @override
  bool get isRetryable => true;
}

/// The operation was cancelled by the app. Screens usually ignore it.
final class CancelledFailure extends AppFailure {
  const CancelledFailure({super.cause}) : super('The request was cancelled.');
}

final class UnexpectedFailure extends AppFailure {
  const UnexpectedFailure({super.cause}) : super('An unexpected error occurred.');
}

/// Base of the failures features define for their own business rules
/// ("the call time has passed"). [AppFailure] is sealed, so features extend
/// this instead; screens match the feature's own type.
abstract class DomainFailure extends AppFailure {
  const DomainFailure(super.message, {super.cause});
}

/// A form was submitted before every required field was valid.
final class IncompleteInput extends DomainFailure {
  const IncompleteInput() : super('The form is incomplete');
}
