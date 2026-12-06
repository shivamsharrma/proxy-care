import 'package:json_annotation/json_annotation.dart';

part '../../../../../generated/features/onboarding/data/dto/request/profile_update_request.g.dart';

/// `PUT /profile/me`.
@JsonSerializable(createFactory: false)
final class ProfileUpdateRequest {
  const ProfileUpdateRequest({required this.role, required this.preferredLanguage});

  /// `USER` or `CARETAKER`.
  final String role;

  /// `EN` or `HI`.
  final String preferredLanguage;

  Map<String, dynamic> toJson() => _$ProfileUpdateRequestToJson(this);
}
