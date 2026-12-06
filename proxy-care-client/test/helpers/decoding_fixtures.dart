import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:proxy_care_client/core/error/mapping/error_mapper.dart';

/// A feature-agnostic DTO for decoding tests: `{"id": …, "label": …}`.
final class TestItem {
  /// Creates an item.
  const TestItem(this.id, this.label);

  /// Decodes `{"id": String, "label": String}`; any other shape throws a
  /// `TypeError`, as generated `fromJson` code does.
  factory TestItem.fromJson(Object? json) {
    final map = json! as Map<String, Object?>;
    return TestItem(map['id']! as String, map['label']! as String);
  }

  /// `id`.
  final String id;

  /// `label`.
  final String label;
}

/// Matches a call or future that throws the `DioException` `InvalidResponseLogger`
/// makes of a body that does not match its DTO.
Matcher get throwsInvalidResponse => throwsA(
  isA<DioException>().having(
    (e) => e.error != null && ErrorMapper.isInvalidResponsePayload(e.error!),
    'error is an invalid payload',
    isTrue,
  ),
);
