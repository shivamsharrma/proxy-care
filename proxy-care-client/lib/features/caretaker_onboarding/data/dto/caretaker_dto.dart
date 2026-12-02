import 'package:json_annotation/json_annotation.dart';

part 'caretaker_dto.g.dart';

/// `CaretakerResponse` of `GET /caretakers/me`, reduced to what C2 reads.
/// The C2 fields are null until saved.
@JsonSerializable(createToJson: false)
final class CaretakerDto {
  /// Creates the DTO.
  const CaretakerDto({
    this.fullName,
    this.sex,
    this.age,
    this.email,
    this.contactNumber,
    this.residentialAddress,
    this.occupation,
    this.maritalStatus,
  });

  /// Decodes the response body.
  factory CaretakerDto.fromJson(Map<String, dynamic> json) => _$CaretakerDtoFromJson(json);

  /// Full name as on Aadhaar.
  final String? fullName;

  /// `FEMALE`, `MALE` or `OTHER`.
  final String? sex;

  /// Whole years.
  final int? age;

  /// Lower-cased email.
  final String? email;

  /// The signed-in phone, E.164.
  final String? contactNumber;

  /// Residential address.
  final String? residentialAddress;

  /// Occupation.
  final String? occupation;

  /// `SINGLE` or `MARRIED`.
  final String? maritalStatus;
}
