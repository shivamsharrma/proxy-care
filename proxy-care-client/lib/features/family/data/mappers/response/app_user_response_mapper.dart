import 'package:proxy_care_client/features/family/data/dto/response/app_user_response.dart';
import 'package:proxy_care_client/features/family/data/mappers/response/patient_response_mapper.dart';
import 'package:proxy_care_client/features/family/domain/entities/user_profile.dart';

extension AppUserResponseMapper on AppUserResponse {
  UserProfile toEntity() => UserProfile(
    fullName: fullName,
    sex: sex,
    age: age,
    address: address,
    patients: [for (final patient in patients) patient.toEntity()],
  );
}
