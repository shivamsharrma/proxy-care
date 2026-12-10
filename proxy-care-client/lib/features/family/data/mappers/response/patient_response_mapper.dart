import 'package:proxy_care_client/shared/models/indian_mobile_number.dart';
import 'package:proxy_care_client/features/family/data/dto/response/patient_response.dart';
import 'package:proxy_care_client/features/family/domain/entities/patient.dart';

extension PatientResponseMapper on PatientResponse {
  Patient toEntity() => Patient(
    id: id,
    relation: relation,
    fullName: fullName,
    age: age,
    sex: sex,
    mobile: _mobileOf(mobile),
    address: address,
    mobilityCategory: mobilityCategory,
    healthNotes: healthNotes,
  );
}

// The server only stores valid numbers; an unreadable one is dropped rather than failing the whole profile.
IndianMobileNumber? _mobileOf(String? e164) => e164 == null ? null : IndianMobileNumber.tryParseInternational(e164);
