import 'package:flutter_test/flutter_test.dart';
import 'package:proxy_care_client/core/error/api/api_error.dart';
import 'package:proxy_care_client/core/error/api/api_error_code.dart';

import '../../helpers/backend_api_error.dart';

/// Mirrors the backend's error body, `com.proxycare.common.api.ApiError
/// {code, message, fieldErrors, meta{traceId, timestamp}}`
/// (`@JsonInclude(NON_NULL)`), built by `ApiErrorFactory` for
/// `GlobalExceptionHandler` and `ApiErrorResponseWriter`. `fieldErrors` is
/// an object of field → first message (`FieldErrors`).
void main() {
  group('ApiError.tryParse', () {
    test('reads code, message, field errors and meta', () {
      final error = ApiError.tryParse(
        apiErrorBody(
          'VALIDATION_FAILED',
          message: 'Validation failed',
          fieldErrors: {
            'age': 'must be less than or equal to 120',
            'fullName': 'must not be blank',
          },
          traceId: 'trace-1',
        ),
      );

      expect(error, isNotNull);
      expect(error!.code, 'VALIDATION_FAILED');
      expect(error.message, 'Validation failed');
      expect(error.fieldErrors, {
        'age': 'must be less than or equal to 120',
        'fullName': 'must not be blank',
      });
      expect(error.meta.traceId, 'trace-1');
      expect(error.meta.timestamp, DateTime.utc(2026, 11, 22, 9, 30));
    });

    test('reads a nested property path as the field name', () {
      final error = ApiError.tryParse(
        apiErrorBody(
          'VALIDATION_FAILED',
          fieldErrors: {'patient.age': 'must be at most 120'},
        ),
      );

      expect(error!.fieldErrors, {'patient.age': 'must be at most 120'});
    });

    test('a body without fieldErrors has no field errors', () {
      final error = ApiError.tryParse(
        apiErrorBody('RESOURCE_NOT_FOUND', message: 'Resource not found'),
      );

      expect(error!.code, 'RESOURCE_NOT_FOUND');
      expect(error.fieldErrors, isEmpty);
      expect(error.meta.traceId, testTraceId);
    });

    test('apiErrorCode is the standard code, or null for an unknown one', () {
      expect(
        ApiError.tryParse(apiErrorBody('ACCESS_DENIED'))!.apiErrorCode,
        ApiErrorCode.accessDenied,
      );
      expect(ApiError.tryParse(apiErrorBody('SOMETHING_NEW'))!.apiErrorCode, isNull);
    });

    test('a body missing a required member is not an ApiError', () {
      for (final body in <Map<String, Object?>>[
        apiErrorBody(null),
        apiErrorBody('UNAUTHENTICATED', includeMeta: false),
        apiErrorBody('INTERNAL_ERROR', traceId: null),
        {...apiErrorBody('INTERNAL_ERROR')}..remove('message'),
      ]) {
        expect(ApiError.tryParse(body), isNull, reason: '$body');
      }
    });

    test('a member of the wrong type is not an ApiError', () {
      final error = ApiError.tryParse({
        'code': 'VALIDATION_FAILED',
        'message': 42,
        'meta': 'not an object',
      });

      expect(error, isNull);
    });

    test('fieldErrors that are not an object of strings are not an ApiError', () {
      for (final fieldErrors in <Object?>[
        [
          {'field': 'age', 'message': 'too high'},
        ],
        'age: too high',
        {'age': 7},
      ]) {
        final error = ApiError.tryParse({
          ...apiErrorBody('VALIDATION_FAILED'),
          'fieldErrors': fieldErrors,
        });

        expect(error, isNull, reason: '$fieldErrors');
      }
    });

    test('a non-JSON or unrelated body is not an ApiError', () {
      for (final body in <Object?>[
        null,
        '',
        '<html><body>Bad gateway</body></html>',
        '{not json',
        'plain text',
        [1, 2, 3],
        42,
        {
          'success': false,
          'error': {'code': 'INTERNAL_ERROR'},
        },
      ]) {
        expect(ApiError.tryParse(body), isNull, reason: '$body');
      }
    });
  });
}
