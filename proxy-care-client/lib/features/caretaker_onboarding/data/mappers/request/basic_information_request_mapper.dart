import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/request/save_basic_information_request.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/basic_information.dart';

extension BasicInformationRequestMapper on BasicInformation {
  SaveBasicInformationRequest toSaveBasicInformationRequest() => SaveBasicInformationRequest(
    fullName: fullName,
    sex: sex,
    age: age,
    email: email,
    residentialAddress: residentialAddress,
    occupation: occupation,
    maritalStatus: maritalStatus,
  );
}
