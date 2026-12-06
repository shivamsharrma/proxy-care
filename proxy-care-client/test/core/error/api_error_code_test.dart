import 'package:flutter_test/flutter_test.dart';
import 'package:proxy_care_client/core/error/api/api_error_code.dart';

/// Mirrors the names in `com.proxycare.common.exception.ErrorCode`. Backend
/// codes are never renamed.
void main() {
  const backendErrorCodes = {
    'VALIDATION_FAILED',
    'MALFORMED_REQUEST',
    'INVALID_PARAMETER',
    'UNSUPPORTED_MEDIA_TYPE',
    'PAYLOAD_TOO_LARGE',
    'UNAUTHENTICATED',
    'ACCESS_DENIED',
    'RESOURCE_NOT_FOUND',
    'RESOURCE_ALREADY_EXISTS',
    'BUSINESS_RULE_VIOLATION',
    'CONCURRENT_MODIFICATION',
    'PROFILE_NOT_FOUND',
    'EXTERNAL_SERVICE_ERROR',
    'EXTERNAL_SERVICE_UNAVAILABLE',
    'INTERNAL_ERROR',
  };

  group('ApiErrorCode', () {
    test('knows every backend ErrorCode', () {
      for (final wire in backendErrorCodes) {
        final code = ApiErrorCode.tryParse(wire);

        expect(code, isNotNull, reason: wire);
        expect(code!.code, wire, reason: wire);
      }
    });

    test('has exactly the backend ErrorCode names', () {
      expect(
        ApiErrorCode.values.map((code) => code.code).toSet(),
        backendErrorCodes,
      );
    });

    test('each backend name maps to its client code', () {
      const expected = {
        'VALIDATION_FAILED': ApiErrorCode.validationFailed,
        'MALFORMED_REQUEST': ApiErrorCode.malformedRequest,
        'INVALID_PARAMETER': ApiErrorCode.invalidParameter,
        'UNSUPPORTED_MEDIA_TYPE': ApiErrorCode.unsupportedMediaType,
        'PAYLOAD_TOO_LARGE': ApiErrorCode.payloadTooLarge,
        'UNAUTHENTICATED': ApiErrorCode.unauthenticated,
        'ACCESS_DENIED': ApiErrorCode.accessDenied,
        'RESOURCE_NOT_FOUND': ApiErrorCode.resourceNotFound,
        'RESOURCE_ALREADY_EXISTS': ApiErrorCode.resourceAlreadyExists,
        'BUSINESS_RULE_VIOLATION': ApiErrorCode.businessRuleViolation,
        'CONCURRENT_MODIFICATION': ApiErrorCode.concurrentModification,
        'PROFILE_NOT_FOUND': ApiErrorCode.profileNotFound,
        'EXTERNAL_SERVICE_ERROR': ApiErrorCode.externalServiceError,
        'EXTERNAL_SERVICE_UNAVAILABLE': ApiErrorCode.externalServiceUnavailable,
        'INTERNAL_ERROR': ApiErrorCode.internalError,
      };

      for (final MapEntry(key: wire, value: code) in expected.entries) {
        expect(ApiErrorCode.tryParse(wire), code, reason: wire);
      }
    });

    test('the old client-only names are not backend codes', () {
      for (final wire in [
        'VALIDATION_ERROR',
        'FORBIDDEN',
        'NOT_FOUND',
        'CONFLICT',
        'UPSTREAM_ERROR',
        'UPSTREAM_TIMEOUT',
        'SERVICE_UNAVAILABLE',
      ]) {
        expect(ApiErrorCode.tryParse(wire), isNull, reason: wire);
      }
    });

    test('an unknown code has no client code', () {
      expect(ApiErrorCode.tryParse('SOMETHING_NEW'), isNull);
      expect(ApiErrorCode.tryParse(''), isNull);
    });
  });
}
