import 'package:json_annotation/json_annotation.dart';
import 'package:proxy_care_client/features/family/data/dto/response/patient_response.dart';
import 'package:proxy_care_client/shared/models/sex.dart';

part '../../../../../generated/features/family/data/dto/response/app_user_response.g.dart';

/// `GET`, `POST` and `PUT /users/me`.
@JsonSerializable(createToJson: false, checked: true)
final class AppUserResponse {
  const AppUserResponse({
    required this.fullName,
    required this.sex,
    this.age,
    required this.address,
    required this.patients,
  });

  factory AppUserResponse.fromJson(Map<String, dynamic> json) => _$AppUserResponseFromJson(json);

  final String fullName;

  final Sex sex;

  final int? age;

  final String address;

  /// In the order added.
  final List<PatientResponse> patients;
}
