import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../error/mapping/error_mapper.dart';

/// Turns a response body that does not match its DTO into a `DioException`,
/// which `ErrorMapper` maps to `ServerFailure.invalidResponse`.
///
/// Pass it as `errorLogger` when creating a Retrofit API class:
/// `PatientApi(dio, errorLogger: ref.watch(parseErrorLoggerProvider))`.
///
/// Retrofit's generated code calls [logError] only when decoding the body
/// failed, and then rethrows the error. Generated `fromJson` code reports a
/// wrong shape as a `TypeError` (for example `null` where a `String` was
/// expected, or an empty body where a DTO is expected), a `FormatException`
/// or, with `checked: true`, a `CheckedFromJsonException`. A `TypeError`
/// would otherwise reach the global error handlers as a programming error
/// (`guardResult` rethrows errors), so it is converted here, where it can
/// only come from decoding. Throwing from [logError] replaces the rethrown
/// error.
final class InvalidResponseLogger implements ParseErrorLogger {
  /// Creates the logger.
  const InvalidResponseLogger();

  @override
  void logError(
    Object error,
    StackTrace stackTrace,
    RequestOptions options, {
    Response<dynamic>? response,
  }) {
    if (ErrorMapper.isInvalidResponsePayload(error)) {
      throw DioException(
        requestOptions: options,
        response: response,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
