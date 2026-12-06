import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proxy_care_client/core/error/api/api_error_code.dart';
import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/core/error/failure/failure_category.dart';
import 'package:proxy_care_client/core/error/mapping/error_mapper.dart';
import 'package:proxy_care_client/core/l10n/error_messages.dart';
import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';

import '../../helpers/backend_api_error.dart';
import '../../helpers/matchers.dart';

final _options = RequestOptions(path: '/bookings');

DioException _dio(DioExceptionType type, {Object? error}) => DioException(requestOptions: _options, type: type, error: error);

DioException _response(int status, [Object? data]) => DioException(
  requestOptions: _options,
  type: DioExceptionType.badResponse,
  response: Response<Object?>(
    requestOptions: _options,
    statusCode: status,
    data: data,
  ),
);

void main() {
  group('DioException types', () {
    final cases = <DioExceptionType, Type>{
      DioExceptionType.connectionTimeout: NetworkFailure,
      DioExceptionType.sendTimeout: NetworkFailure,
      DioExceptionType.receiveTimeout: NetworkFailure,
      DioExceptionType.transformTimeout: NetworkFailure,
      DioExceptionType.cancel: CancelledFailure,
      DioExceptionType.connectionError: NetworkFailure,
      DioExceptionType.badCertificate: NetworkFailure,
      DioExceptionType.unknown: UnexpectedFailure,
    };

    for (final MapEntry(key: type, value: expected) in cases.entries) {
      test('$type → $expected', () {
        final error = _dio(type);
        final mapped = ErrorMapper.map(error);

        expect(mapped.runtimeType, expected);
        expect(mapped.cause, same(error));
      });
    }

    test('only the client timeouts are timeouts', () {
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.transformTimeout,
      ]) {
        expect((ErrorMapper.map(_dio(type)) as NetworkFailure).isTimeout, isTrue, reason: '$type');
      }
      for (final type in [DioExceptionType.connectionError, DioExceptionType.badCertificate]) {
        expect((ErrorMapper.map(_dio(type)) as NetworkFailure).isTimeout, isFalse, reason: '$type');
      }
    });

    test('unknown wrapping an AppFailure returns it', () {
      const inner = NotFoundFailure();
      expect(
        ErrorMapper.map(_dio(DioExceptionType.unknown, error: inner)),
        same(inner),
      );
    });

    test('unknown wrapping a decoding error is an invalid response', () {
      final mapped = ErrorMapper.map(
        _dio(DioExceptionType.unknown, error: const FormatException('<html>')),
      );

      expect(mapped, isInvalidResponseFailure);
    });

    test('unknown wrapping the cast of the body is invalid', () {
      final mapped = ErrorMapper.map(
        _dio(DioExceptionType.unknown, error: TypeError()),
      );

      expect(mapped, isInvalidResponseFailure);
    });
  });

  group('HTTP status codes', () {
    final cases = <int, Type>{
      400: ValidationFailure,
      401: UnauthorizedFailure,
      403: ForbiddenFailure,
      404: NotFoundFailure,
      408: NetworkFailure,
      405: ServerFailure,
      406: ServerFailure,
      409: ConflictFailure,
      410: NotFoundFailure,
      412: ConflictFailure,
      413: ServerFailure,
      415: ServerFailure,
      422: BusinessRuleFailure,
      428: ServerFailure,
      429: RateLimitedFailure,
      500: ServerFailure,
      502: ServerFailure,
      503: ServiceUnavailableFailure,
      504: NetworkFailure,
    };

    for (final MapEntry(key: status, value: expected) in cases.entries) {
      test('$status → $expected', () {
        final mapped = ErrorMapper.map(_response(status));

        expect(mapped.runtimeType, expected);
        if (mapped is ServerFailure) expect(mapped.statusCode, status);
      });
    }

    test('408 and 504 are timeouts', () {
      for (final status in [408, 504]) {
        final mapped = ErrorMapper.map(_response(status));

        expect((mapped as NetworkFailure).isTimeout, isTrue, reason: '$status');
      }
    });

    test('a response without a status is a server error', () {
      final error = DioException(
        requestOptions: _options,
        type: DioExceptionType.badResponse,
      );

      expect(ErrorMapper.map(error), isA<ServerFailure>());
    });
  });

  group('ApiError bodies', () {
    test('keeps the api error, its code and trace id', () {
      final mapped = ErrorMapper.map(
        _response(
          409,
          apiErrorBody(
            'RESOURCE_ALREADY_EXISTS',
            message: 'The requested operation conflicts with existing data',
            traceId: '4bf92f3577b34da6a3ce929d0e0e4736',
          ),
        ),
      );

      expect(mapped, isA<ConflictFailure>());
      expect(mapped.code, 'RESOURCE_ALREADY_EXISTS');
      expect(mapped.apiErrorCode, ApiErrorCode.resourceAlreadyExists);
      expect(mapped.traceId, '4bf92f3577b34da6a3ce929d0e0e4736');
      expect(
        mapped.apiError!.message,
        'The requested operation conflicts with existing data',
      );
    });

    test('the failure message is the type default, not the server text', () {
      final mapped = ErrorMapper.map(
        _response(409, apiErrorBody('RESOURCE_ALREADY_EXISTS')),
      );

      expect(mapped.message, const ConflictFailure().message);
    });

    test('keeps an unknown code as sent and classifies by status', () {
      final conflict = ErrorMapper.map(
        _response(409, apiErrorBody('EMAIL_ALREADY_IN_USE')),
      );
      final notFound = ErrorMapper.map(
        _response(404, apiErrorBody('APP_USER_NOT_FOUND')),
      );

      expect(conflict.code, 'EMAIL_ALREADY_IN_USE');
      expect(conflict.apiErrorCode, isNull);
      expect(conflict, isA<ConflictFailure>());
      expect(conflict.traceId, testTraceId);
      expect(notFound, isA<NotFoundFailure>());
      expect(notFound.code, 'APP_USER_NOT_FOUND');
      expect(notFound.apiErrorCode, isNull);
    });

    test('a body without a code is not an ApiError: the status decides', () {
      final mapped = ErrorMapper.map(_response(401, apiErrorBody(null)));

      expect(mapped, isA<UnauthorizedFailure>());
      expect(mapped.apiError, isNull);
      expect(mapped.code, isNull);
    });

    test('a body without meta is not an ApiError: the status decides', () {
      final mapped = ErrorMapper.map(
        _response(403, apiErrorBody('ACCESS_DENIED', includeMeta: false)),
      );

      expect(mapped, isA<ForbiddenFailure>());
      expect(mapped.apiError, isNull);
      expect(mapped.traceId, isNull);
    });

    test('a JSON text body is not parsed: the status decides', () {
      final mapped = ErrorMapper.map(
        _response(
          403,
          '{"code":"ACCESS_DENIED","message":"Access denied",'
          '"meta":{"traceId":"t-1","timestamp":"2026-11-22T09:30:00Z"}}',
        ),
      );

      expect(mapped, isA<ForbiddenFailure>());
      expect(mapped.apiError, isNull);
    });

    test('a non-JSON or unrelated body falls back to the HTTP status', () {
      for (final (status, expected, message) in [
        (400, ValidationFailure, const ValidationFailure().message),
        (401, UnauthorizedFailure, const UnauthorizedFailure().message),
        (403, ForbiddenFailure, const ForbiddenFailure().message),
        (404, NotFoundFailure, const NotFoundFailure().message),
        (502, ServerFailure, const ServerFailure().message),
      ]) {
        for (final body in <Object?>[
          '<html>Bad gateway</html>',
          {
            'success': false,
            'error': {'code': 'INTERNAL_ERROR'},
          },
          {'error': 'nope'},
          null,
        ]) {
          final mapped = ErrorMapper.map(_response(status, body));

          expect(mapped.runtimeType, expected, reason: '$status $body');
          expect(mapped.apiError, isNull, reason: '$status $body');
          expect(mapped.code, isNull, reason: '$status $body');
          expect(mapped.traceId, isNull, reason: '$status $body');
          expect(mapped.message, message, reason: '$status $body');
        }
      }
    });

    test('the HTTP status stays authoritative over the code', () {
      final mapped = ErrorMapper.map(
        _response(401, apiErrorBody('VALIDATION_FAILED')),
      );

      expect(mapped, isA<UnauthorizedFailure>());
    });
  });

  group('backend codes by status', () {
    test('400 INVALID_PARAMETER is a validation failure without fields', () {
      final mapped = ErrorMapper.map(
        _response(
          400,
          apiErrorBody(
            'INVALID_PARAMETER',
            message: 'HTTP method not supported',
          ),
        ),
      );

      expect(mapped, isA<ValidationFailure>());
      expect(mapped.apiErrorCode, ApiErrorCode.invalidParameter);
      expect((mapped as ValidationFailure).fieldErrors, isEmpty);
      expect(mapped.traceId, testTraceId);
    });

    test('415 UNSUPPORTED_MEDIA_TYPE is a non-retryable server failure', () {
      final mapped = ErrorMapper.map(
        _response(
          415,
          apiErrorBody(
            'UNSUPPORTED_MEDIA_TYPE',
            message: 'Unsupported media type',
          ),
        ),
      );

      expect(mapped, isA<ServerFailure>());
      expect((mapped as ServerFailure).statusCode, 415);
      expect(mapped.apiErrorCode, ApiErrorCode.unsupportedMediaType);
      expect(mapped.isRetryable, isFalse);
    });

    test('401 UNAUTHENTICATED is unauthorized', () {
      final mapped = ErrorMapper.map(
        _response(401, apiErrorBody('UNAUTHENTICATED')),
      );

      expect(mapped, isA<UnauthorizedFailure>());
      expect(mapped.apiErrorCode, ApiErrorCode.unauthenticated);
      expect(mapped.traceId, testTraceId);
    });

    test('403 ACCESS_DENIED is forbidden', () {
      final mapped = ErrorMapper.map(
        _response(403, apiErrorBody('ACCESS_DENIED', message: 'Access denied')),
      );

      expect(mapped, isA<ForbiddenFailure>());
      expect(mapped.code, 'ACCESS_DENIED');
      expect(mapped.apiErrorCode, ApiErrorCode.accessDenied);
      expect(mapped.traceId, testTraceId);
    });

    test('404 RESOURCE_NOT_FOUND and PROFILE_NOT_FOUND are not found', () {
      final notFound = ErrorMapper.map(
        _response(404, apiErrorBody('RESOURCE_NOT_FOUND')),
      );
      final noProfile = ErrorMapper.map(
        _response(404, apiErrorBody('PROFILE_NOT_FOUND')),
      );

      expect(notFound, isA<NotFoundFailure>());
      expect(notFound.apiErrorCode, ApiErrorCode.resourceNotFound);
      expect(notFound.traceId, testTraceId);
      expect(noProfile, isA<NotFoundFailure>());
      expect(noProfile.apiErrorCode, ApiErrorCode.profileNotFound);
    });

    test('409 RESOURCE_ALREADY_EXISTS and CONCURRENT_MODIFICATION are '
        'conflicts', () {
      for (final (wire, code) in [
        ('RESOURCE_ALREADY_EXISTS', ApiErrorCode.resourceAlreadyExists),
        ('CONCURRENT_MODIFICATION', ApiErrorCode.concurrentModification),
      ]) {
        final mapped = ErrorMapper.map(_response(409, apiErrorBody(wire)));

        expect(mapped, isA<ConflictFailure>(), reason: wire);
        expect(mapped.apiErrorCode, code, reason: wire);
        expect(mapped.traceId, testTraceId, reason: wire);
      }
    });

    test('a 422 BUSINESS_RULE_VIOLATION is a business-rule failure, not a validation error', () {
      final mapped = ErrorMapper.map(
        _response(422, apiErrorBody('BUSINESS_RULE_VIOLATION')),
      );

      expect(mapped, isA<BusinessRuleFailure>());
      expect(mapped.apiErrorCode, ApiErrorCode.businessRuleViolation);
      expect(mapped.traceId, testTraceId);
    });

    test('a 422 with an unknown code is a business-rule failure', () {
      final mapped = ErrorMapper.map(
        _response(422, apiErrorBody('PAYOUT_NAME_MISMATCH')),
      );

      expect(mapped, isA<BusinessRuleFailure>());
      expect(mapped.code, 'PAYOUT_NAME_MISMATCH');
      expect(mapped.apiErrorCode, isNull);
      expect(mapped.message, const BusinessRuleFailure().message);
    });

    test('413 PAYLOAD_TOO_LARGE is a server error', () {
      final mapped = ErrorMapper.map(
        _response(413, apiErrorBody('PAYLOAD_TOO_LARGE')),
      );

      expect(mapped, isA<ServerFailure>());
      expect(mapped.apiErrorCode, ApiErrorCode.payloadTooLarge);
    });

    test('500 INTERNAL_ERROR is a retryable server failure', () {
      final mapped = ErrorMapper.map(
        _response(500, apiErrorBody('INTERNAL_ERROR')),
      );

      expect(mapped, isA<ServerFailure>());
      expect(mapped.apiErrorCode, ApiErrorCode.internalError);
      expect(mapped.traceId, testTraceId);
      expect(mapped.isRetryable, isTrue);
    });

    test('502 EXTERNAL_SERVICE_ERROR is a server failure', () {
      final mapped = ErrorMapper.map(
        _response(502, apiErrorBody('EXTERNAL_SERVICE_ERROR')),
      );

      expect(mapped, isA<ServerFailure>());
      expect(mapped.apiErrorCode, ApiErrorCode.externalServiceError);
      expect(mapped.traceId, testTraceId);
    });

    test('503 EXTERNAL_SERVICE_UNAVAILABLE is service unavailable', () {
      final mapped = ErrorMapper.map(
        _response(503, apiErrorBody('EXTERNAL_SERVICE_UNAVAILABLE')),
      );

      expect(mapped, isA<ServiceUnavailableFailure>());
      expect(mapped.apiErrorCode, ApiErrorCode.externalServiceUnavailable);
    });

    test('the EXTERNAL_SERVICE_UNAVAILABLE code wins on another status', () {
      final mapped = ErrorMapper.map(
        _response(502, apiErrorBody('EXTERNAL_SERVICE_UNAVAILABLE')),
      );

      expect(mapped, isA<ServiceUnavailableFailure>());
    });
  });

  group('retryable failures', () {
    test('timeouts, conflicts, rate limits, outages and 5xx can be retried', () {
      for (final status in [408, 409, 429, 500, 502, 503, 504]) {
        expect(ErrorMapper.map(_response(status)).isRetryable, isTrue, reason: '$status');
      }
      expect(ErrorMapper.map(_dio(DioExceptionType.connectionError)).isRetryable, isTrue);
    });

    test('client errors, business rules and bad responses are not retried', () {
      for (final status in [400, 401, 403, 404, 413, 415, 422, 428]) {
        expect(ErrorMapper.map(_response(status)).isRetryable, isFalse, reason: '$status');
      }
      expect(ErrorMapper.map(const FormatException()).isRetryable, isFalse);
      expect(ErrorMapper.map(_dio(DioExceptionType.cancel)).isRetryable, isFalse);
    });

    test('a 500 with a conflict code is still a server failure', () {
      final mapped = ErrorMapper.map(
        _response(500, apiErrorBody('CONCURRENT_MODIFICATION')),
      );

      expect(mapped, isA<ServerFailure>());
      expect(mapped.apiErrorCode, ApiErrorCode.concurrentModification);
    });
  });

  group('validation failures', () {
    test('field errors from the fieldErrors object', () {
      final mapped = ErrorMapper.map(
        _response(
          400,
          apiErrorBody(
            'VALIDATION_FAILED',
            message: 'Validation failed',
            fieldErrors: {
              'email': 'Invalid email address',
              'mobile': 'Enter 10 digits',
              'patient.age': 'must be at most 120',
            },
          ),
        ),
      );

      expect(mapped, isA<ValidationFailure>());
      final validation = mapped as ValidationFailure;
      expect(validation.apiErrorCode, ApiErrorCode.validationFailed);
      expect(validation.fieldErrors, {
        'email': 'Invalid email address',
        'mobile': 'Enter 10 digits',
        'patient.age': 'must be at most 120',
      });
      expect(validation.traceId, testTraceId);
    });

    test('a 400 malformed request is a general validation failure', () {
      final mapped = ErrorMapper.map(
        _response(
          400,
          apiErrorBody('MALFORMED_REQUEST', message: 'Invalid request'),
        ),
      );

      expect(mapped, isA<ValidationFailure>());
      expect(mapped.apiErrorCode, ApiErrorCode.malformedRequest);
      expect((mapped as ValidationFailure).fieldErrors, isEmpty);
      expect(mapped.traceId, testTraceId);
    });

    test('field errors on another 4xx still make a validation failure', () {
      final mapped = ErrorMapper.map(
        _response(
          409,
          apiErrorBody(
            'RESOURCE_ALREADY_EXISTS',
            fieldErrors: {'email': 'Already in use'},
          ),
        ),
      );

      expect(mapped, isA<ValidationFailure>());
    });

    test('field errors on a 5xx stay a server error', () {
      final mapped = ErrorMapper.map(
        _response(
          500,
          apiErrorBody(
            'INTERNAL_ERROR',
            fieldErrors: {'otp': 'Code expired'},
          ),
        ),
      );

      expect(mapped, isA<ServerFailure>());
    });

    test('a 400 without a body is a general validation failure', () {
      final mapped = ErrorMapper.map(_response(400));

      expect(mapped, isA<ValidationFailure>());
      expect((mapped as ValidationFailure).fieldErrors, isEmpty);
    });

    test('the validation failure marks the invalid fields for inline errors', () {
      final failure = ErrorMapper.map(
        _response(
          400,
          apiErrorBody(
            'VALIDATION_FAILED',
            fieldErrors: {'emergencyContact': 'must be 10 digits'},
          ),
        ),
      ) as ValidationFailure;

      expect(failure.code, 'VALIDATION_FAILED');
      expect(failure.fieldErrors.keys, {'emergencyContact'});
      expect(failure.hasErrorFor('emergencyContact'), isTrue);
      expect(failure.hasErrorFor('age'), isFalse);
      expect(failure.hasErrorFor(''), isFalse);
    });
  });

  group('user-facing text', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    const serverMessage = 'Anita Deshmukh (+919876543210) is already registered';
    const serverFieldMessage = 'Anita Deshmukh is not a valid name';

    ValidationFailure validationFailure() => ErrorMapper.map(
      _response(
        400,
        apiErrorBody(
          'VALIDATION_FAILED',
          message: serverMessage,
          fieldErrors: {'fullName': serverFieldMessage},
        ),
      ),
    ) as ValidationFailure;

    test('the failure carries its default message and logs no server text', () {
      for (final (status, code, expected) in [
        (400, 'VALIDATION_FAILED', const ValidationFailure()),
        (401, 'UNAUTHENTICATED', const UnauthorizedFailure()),
        (403, 'ACCESS_DENIED', const ForbiddenFailure()),
        (404, 'PROFILE_NOT_FOUND', const NotFoundFailure()),
        (409, 'RESOURCE_ALREADY_EXISTS', const ConflictFailure()),
        (422, 'BUSINESS_RULE_VIOLATION', const BusinessRuleFailure()),
        (500, 'INTERNAL_ERROR', const ServerFailure()),
      ]) {
        final mapped = ErrorMapper.map(
          _response(
            status,
            apiErrorBody(
              code,
              message: serverMessage,
              fieldErrors: status == 400 ? {'fullName': serverFieldMessage} : null,
            ),
          ),
        );

        expect(mapped.message, expected.message, reason: code);
        expect('$mapped', isNot(contains('Anita')), reason: code);
      }
    });

    test('the server text stays on apiError, for the popup', () {
      expect(validationFailure().apiError!.message, serverMessage);
    });

    test('the shown message comes from the failure kind, not the server', () {
      final shown = l10n.failureMessage(validationFailure());

      expect(shown, l10n.errorMessage(FailureCategory.validation));
      expect(shown, isNot(contains('+919876543210')));
      expect(shown, isNot(contains(serverFieldMessage)));
    });

    test('a field shows the localized message, not the server text', () {
      final failure = validationFailure();

      expect(l10n.fieldErrorMessage(failure, 'fullName'), l10n.errorValidation);
      expect(l10n.fieldErrorMessage(failure, 'age'), isNull);
    });

    test('the validation failure never prints the server field text', () {
      final failure = validationFailure();

      expect('$failure', isNot(contains('Anita')));
      expect(failure.message, isNot(contains('Anita')));
    });
  });

  group('serialization errors', () {
    test('invalid JSON', () {
      final mapped = ErrorMapper.map(const FormatException('Unexpected character'));

      expect(mapped, isInvalidResponseFailure);
    });

    test('checked fromJson failure', () {
      final error = CheckedFromJsonException(
        const {'id': 1},
        'id',
        'UserDto',
        'type int is not a subtype of String',
      );

      final mapped = ErrorMapper.map(error);

      expect(mapped, isInvalidResponseFailure);
      expect(mapped.cause, same(error));
    });

    test('a cast failure of a body is an invalid response', () {
      expect(ErrorMapper.map(TypeError()), isInvalidResponseFailure);
    });
  });

  group('unexpected errors', () {
    test('an AppFailure passes through unchanged', () {
      const error = ForbiddenFailure();
      expect(ErrorMapper.map(error), same(error));
    });

    test('any other exception is unexpected and keeps its cause', () {
      final error = Exception('boom');
      final mapped = ErrorMapper.map(error);

      expect(mapped, isA<UnexpectedFailure>());
      expect(mapped.cause, same(error));
    });

    test('an Error is unexpected too (the guard decides whether to catch it)', () {
      expect(ErrorMapper.map(StateError('bug')), isA<UnexpectedFailure>());
    });
  });
}
