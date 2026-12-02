import 'package:json_annotation/json_annotation.dart';

part 'app_user_dto.g.dart';

/// `AppUserResponse` of `GET`, `POST` and `PUT /users/me`.
@JsonSerializable(createToJson: false)
final class AppUserDto {
  /// Creates the DTO.
  const AppUserDto({
    required this.fullName,
    required this.sex,
    this.age,
    required this.address,
    required this.patients,
  });

  /// Decodes the response body.
  factory AppUserDto.fromJson(Map<String, dynamic> json) => _$AppUserDtoFromJson(json);

  /// The User's full name.
  final String fullName;

  /// `FEMALE`, `MALE` or `OTHER`.
  final String sex;

  /// Whole years; null when not given.
  final int? age;

  /// The User's address.
  final String address;

  /// The linked family members, in the order added.
  final List<PatientDto> patients;
}

/// `PatientResponse`: one linked family member.
@JsonSerializable(createToJson: false)
final class PatientDto {
  /// Creates the DTO.
  const PatientDto({
    required this.id,
    required this.relation,
    required this.fullName,
    required this.age,
    required this.sex,
    this.mobile,
    required this.address,
    required this.mobilityCategory,
    this.healthNotes,
  });

  /// Decodes one patient.
  factory PatientDto.fromJson(Map<String, dynamic> json) => _$PatientDtoFromJson(json);

  /// The patient id (UUID).
  final String id;

  /// `FATHER`, `MOTHER`, `SPOUSE`, `GRANDPARENT`, `SIBLING` or `OTHER`.
  final String relation;

  /// Their full name.
  final String fullName;

  /// Whole years.
  final int age;

  /// `FEMALE`, `MALE` or `OTHER`.
  final String sex;

  /// E.164 (`+919876543210`); null when none.
  final String? mobile;

  /// Where they live.
  final String address;

  /// `AMBULATORY`, `WHEELCHAIR` or `BEDRIDDEN`.
  final String mobilityCategory;

  /// Null when none.
  final String? healthNotes;
}
