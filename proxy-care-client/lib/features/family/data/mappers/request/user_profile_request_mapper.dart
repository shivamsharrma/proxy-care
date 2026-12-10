import 'package:proxy_care_client/features/family/data/dto/request/save_app_user_request.dart';
import 'package:proxy_care_client/features/family/data/mappers/request/patient_request_mapper.dart';
import 'package:proxy_care_client/features/family/domain/entities/user_profile.dart';

extension UserProfileRequestMapper on UserProfile {
  SaveAppUserRequest toSaveAppUserRequest() => SaveAppUserRequest(
    fullName: fullName,
    sex: sex,
    age: age,
    address: address,
    patients: [for (final patient in patients) patient.toSavePatientRequest()],
  );
}
