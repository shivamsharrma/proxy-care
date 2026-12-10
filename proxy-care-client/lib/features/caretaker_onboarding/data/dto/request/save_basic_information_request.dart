import 'package:json_annotation/json_annotation.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/marital_status.dart';
import 'package:proxy_care_client/shared/models/sex.dart';

part '../../../../../generated/features/caretaker_onboarding/data/dto/request/save_basic_information_request.g.dart';

/// `PUT /caretakers/me/basic-information`.
@JsonSerializable(createFactory: false, includeIfNull: false)
final class SaveBasicInformationRequest {
  const SaveBasicInformationRequest({
    required this.fullName,
    required this.sex,
    required this.age,
    required this.email,
    required this.residentialAddress,
    this.occupation,
    this.maritalStatus,
  });

  /// 2–80 characters, trimmed.
  final String fullName;

  final Sex sex;

  /// 18–70.
  final int age;

  /// Lower-cased, at most 254 characters.
  final String email;

  /// 1–300 characters.
  final String residentialAddress;

  /// At most 100 characters.
  final String? occupation;

  final MaritalStatus? maritalStatus;

  Map<String, dynamic> toJson() => _$SaveBasicInformationRequestToJson(this);
}
