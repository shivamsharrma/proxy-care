import 'package:proxy_care_client/shared/models/indian_mobile_number.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/response/caretaker_response.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/caretaker_details.dart';

extension CaretakerResponseMapper on CaretakerResponse {
  CaretakerDetails toEntity() {
    final phone = contactNumber;
    return CaretakerDetails(
      contactNumber: phone == null ? null : IndianMobileNumber.tryParseInternational(phone),
      fullName: fullName,
      sex: sex,
      age: age,
      email: email,
      residentialAddress: residentialAddress,
      occupation: occupation,
      maritalStatus: maritalStatus,
    );
  }
}
