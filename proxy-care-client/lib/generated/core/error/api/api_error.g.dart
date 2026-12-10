// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../../core/error/api/api_error.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiError _$ApiErrorFromJson(Map<String, dynamic> json) => ApiError(
  code: json['code'] as String,
  message: json['message'] as String,
  meta: ResponseMeta.fromJson(json['meta'] as Map<String, dynamic>),
  fieldErrors:
      (json['fieldErrors'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      {},
);

ResponseMeta _$ResponseMetaFromJson(Map<String, dynamic> json) => ResponseMeta(
  traceId: json['traceId'] as String,
  timestamp: DateTime.parse(json['timestamp'] as String),
);
