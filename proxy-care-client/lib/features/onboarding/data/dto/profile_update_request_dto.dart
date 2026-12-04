import 'package:json_annotation/json_annotation.dart';

part 'profile_update_request_dto.g.dart';

/// `ProfileUpdateRequest` of `PUT /profile/me`.
@JsonSerializable(createFactory: false)
final class ProfileUpdateRequestDto {
  /// Creates the request.
  const ProfileUpdateRequestDto({required this.role, required this.preferredLanguage});

  /// `USER` or `CARETAKER`.
  final String role;

  /// `EN` or `HI`.
  final String preferredLanguage;

  /// The JSON body.
  Map<String, dynamic> toJson() => _$ProfileUpdateRequestDtoToJson(this);
}
