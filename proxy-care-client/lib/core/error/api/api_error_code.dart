/// HTTP status codes stay authoritative for transport-level classification;
/// a code only refines what the status leaves open (for example a 422 that
/// is a business-rule violation rather than invalid input). The backend
/// may add codes: an unknown code is kept as a raw string and the error is
/// classified by its HTTP status.
enum ApiErrorCode {
  validationFailed('VALIDATION_FAILED'),

  malformedRequest('MALFORMED_REQUEST'),

  invalidParameter('INVALID_PARAMETER'),

  unauthenticated('UNAUTHENTICATED'),

  accessDenied('ACCESS_DENIED'),

  resourceNotFound('RESOURCE_NOT_FOUND'),

  profileNotFound('PROFILE_NOT_FOUND'),

  resourceAlreadyExists('RESOURCE_ALREADY_EXISTS'),

  concurrentModification('CONCURRENT_MODIFICATION'),

  payloadTooLarge('PAYLOAD_TOO_LARGE'),

  unsupportedMediaType('UNSUPPORTED_MEDIA_TYPE'),

  businessRuleViolation('BUSINESS_RULE_VIOLATION'),

  internalError('INTERNAL_ERROR'),

  externalServiceError('EXTERNAL_SERVICE_ERROR'),

  externalServiceUnavailable('EXTERNAL_SERVICE_UNAVAILABLE');

  const ApiErrorCode(this.code);

  final String code;

  static ApiErrorCode? tryParse(String code) => values.where((apiErrorCode) => apiErrorCode.code == code).firstOrNull;
}
