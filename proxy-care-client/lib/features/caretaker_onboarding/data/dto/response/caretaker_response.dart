import 'package:json_annotation/json_annotation.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/marital_status.dart';
import 'package:proxy_care_client/shared/models/sex.dart';

part '../../../../../generated/features/caretaker_onboarding/data/dto/response/caretaker_response.g.dart';

/// `GET /caretakers/me`, reduced to the basic information fields.
@JsonSerializable(createToJson: false, checked: true)
final class CaretakerResponse {
  const CaretakerResponse({
    this.fullName,
    this.sex,
    this.age,
    this.email,
    this.contactNumber,
    this.residentialAddress,
    this.occupation,
    this.maritalStatus,
  });

  factory CaretakerResponse.fromJson(Map<String, dynamic> json) => _$CaretakerResponseFromJson(json);

  final String? fullName;

  final Sex? sex;

  final int? age;

  final String? email;

  /// E.164.
  final String? contactNumber;

  final String? residentialAddress;

  final String? occupation;

  final MaritalStatus? maritalStatus;
}
