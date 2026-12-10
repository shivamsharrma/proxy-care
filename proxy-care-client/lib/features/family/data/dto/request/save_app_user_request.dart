import 'package:json_annotation/json_annotation.dart';
import 'package:proxy_care_client/features/family/data/dto/request/save_patient_request.dart';
import 'package:proxy_care_client/shared/models/sex.dart';

part '../../../../../generated/features/family/data/dto/request/save_app_user_request.g.dart';

/// `POST` and `PUT /users/me`: the user's details and the full list of family members, which replaces the saved one.
@JsonSerializable(createFactory: false, includeIfNull: false, explicitToJson: true)
final class SaveAppUserRequest {
  const SaveAppUserRequest({
    required this.fullName,
    required this.sex,
    this.age,
    required this.address,
    required this.patients,
  });

  /// 2–50 characters, trimmed.
  final String fullName;

  final Sex sex;

  /// 18–120.
  final int? age;

  /// 1–300 characters.
  final String address;

  /// Every family member to keep: with an id to edit, without to add.
  final List<SavePatientRequest> patients;

  Map<String, dynamic> toJson() => _$SaveAppUserRequestToJson(this);
}
