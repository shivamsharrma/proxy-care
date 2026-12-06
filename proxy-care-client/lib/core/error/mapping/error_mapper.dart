import 'package:dio/dio.dart';
import 'package:json_annotation/json_annotation.dart';

import '../api/api_error.dart';
import '../api/api_error_code.dart';
import '../failure/failure.dart';

/// Translates any infrastructure error into an [AppFailure].
/// The only place that knows Dio's exceptions, HTTP statuses and the `ApiError` body.
abstract final class ErrorMapper {
  static AppFailure map(Object error) => switch (error) {
    AppFailure() => error,
    DioException() => _fromDioException(error),
    _ when isInvalidResponsePayload(error) => ServerFailure.invalidResponse(cause: error),
    _ => UnexpectedFailure(cause: error),
  };

  static bool isInvalidResponsePayload(Object error) => error is TypeError || error is FormatException || error is CheckedFromJsonException;

  static AppFailure _fromDioException(DioException dioException) {
    switch (dioException.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return NetworkFailure.timeout(cause: dioException);
      case DioExceptionType.cancel:
        return CancelledFailure(cause: dioException);
      case DioExceptionType.connectionError:
        return NetworkFailure(cause: dioException);
      case DioExceptionType.badCertificate:
        return NetworkFailure(message: 'The server certificate was rejected.', cause: dioException);
      case DioExceptionType.badResponse:
        final response = dioException.response;
        return _fromResponse(response?.statusCode, response?.data, dioException);
      case DioExceptionType.unknown:
        final inner = dioException.error;
        if (inner is AppFailure) return inner;
        if (inner != null && isInvalidResponsePayload(inner)) {
          return ServerFailure.invalidResponse(statusCode: dioException.response?.statusCode, cause: dioException);
        }
        return UnexpectedFailure(cause: dioException);
    }
  }

  static AppFailure _fromResponse(int? statusCode, Object? body, Object cause) {
    final apiError = ApiError.tryParse(body);
    final isClientError = statusCode != null && statusCode >= 400 && statusCode < 500;
    final hasFieldErrors = apiError != null && apiError.fieldErrors.isNotEmpty;

    if (statusCode == 400 || (isClientError && hasFieldErrors)) {
      return ValidationFailure(apiError: apiError, cause: cause);
    }
    if (statusCode == 503 || apiError?.apiErrorCode == ApiErrorCode.externalServiceUnavailable) {
      return ServiceUnavailableFailure(apiError: apiError, cause: cause);
    }
    return switch (statusCode) {
      401 => UnauthorizedFailure(apiError: apiError, cause: cause),
      403 => ForbiddenFailure(apiError: apiError, cause: cause),
      404 || 410 => NotFoundFailure(apiError: apiError, cause: cause),
      408 || 504 => NetworkFailure.timeout(apiError: apiError, cause: cause),
      409 || 412 => ConflictFailure(apiError: apiError, cause: cause),
      422 => BusinessRuleFailure(apiError: apiError, cause: cause),
      429 => RateLimitedFailure(apiError: apiError, cause: cause),
      _ => ServerFailure(statusCode: statusCode, apiError: apiError, cause: cause),
    };
  }
}
