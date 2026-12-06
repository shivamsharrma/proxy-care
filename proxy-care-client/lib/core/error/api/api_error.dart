import 'package:json_annotation/json_annotation.dart';

import 'api_error_code.dart';

part '../../../generated/core/error/api/api_error.g.dart';

@JsonSerializable(createToJson: false)
final class ApiError {
  const ApiError({
    required this.code,
    required this.message,
    required this.meta,
    this.fieldErrors = const {},
  });

  factory ApiError.fromJson(Map<String, Object?> json) => _$ApiErrorFromJson(json);

  /// Reads Dio's decoded [body].
  /// Null when it is not an `ApiError` (an HTML gateway page, an empty body, a missing member): the HTTP status then classifies the error.
  static ApiError? tryParse(Object? body) {
    if (body is! Map<String, Object?>) return null;
    try {
      return ApiError.fromJson(body);
    } on TypeError {
      return null;
    }
  }

  final String code;

  final String message;

  @JsonKey(defaultValue: <String, String>{})
  final Map<String, String> fieldErrors;

  final ResponseMeta meta;

  ApiErrorCode? get apiErrorCode => ApiErrorCode.tryParse(code);
}

@JsonSerializable(createToJson: false)
final class ResponseMeta {
  const ResponseMeta({required this.traceId, required this.timestamp});

  factory ResponseMeta.fromJson(Map<String, Object?> json) => _$ResponseMetaFromJson(json);

  final String traceId;

  final DateTime timestamp;
}
