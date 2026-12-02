import 'package:json_annotation/json_annotation.dart';

part 'save_app_user_request_dto.g.dart';

/// `SaveAppUserRequest` of `POST` and `PUT /users/me`: the User's details
/// and the full list of family members (it replaces the saved one).
@JsonSerializable(createFactory: false, includeIfNull: false, explicitToJson: true)
final class SaveAppUserRequestDto {
  /// Creates the request.
  const SaveAppUserRequestDto({
    required this.fullName,
    required this.sex,
    this.age,
    required this.address,
    required this.patients,
  });

  /// 2–50 characters, trimmed.
  final String fullName;

  /// `FEMALE`, `MALE` or `OTHER`.
  final String sex;

  /// 18–120; left out when not given.
  final int? age;

  /// 1–300 characters.
  final String address;

  /// Every family member to keep: with an id to edit, without to add.
  final List<SavePatientRequestDto> patients;

  /// The JSON body.
  Map<String, dynamic> toJson() => _$SaveAppUserRequestDtoToJson(this);
}

/// `SavePatientRequest`: one family member in [SaveAppUserRequestDto].
@JsonSerializable(createFactory: false, includeIfNull: false)
final class SavePatientRequestDto {
  /// Creates the entry.
  const SavePatientRequestDto({
    this.id,
    required this.relation,
    required this.fullName,
    required this.age,
    required this.sex,
    this.mobile,
    required this.address,
    required this.mobilityCategory,
    this.healthNotes,
  });

  /// The patient id to edit; left out for a new family member.
  final String? id;

  /// `FATHER`, `MOTHER`, `SPOUSE`, `GRANDPARENT`, `SIBLING` or `OTHER`.
  final String relation;

  /// 2–80 characters, trimmed.
  final String fullName;

  /// 0–120.
  final int age;

  /// `FEMALE`, `MALE` or `OTHER`.
  final String sex;

  /// E.164 (`+91` then 10 digits); left out when none.
  final String? mobile;

  /// 1–300 characters.
  final String address;

  /// `AMBULATORY`, `WHEELCHAIR` or `BEDRIDDEN`.
  final String mobilityCategory;

  /// At most 500 characters; left out when none.
  final String? healthNotes;

  /// The JSON object.
  Map<String, dynamic> toJson() => _$SavePatientRequestDtoToJson(this);
}
