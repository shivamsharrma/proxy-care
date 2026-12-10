import 'package:proxy_care_client/features/family/data/dto/request/save_patient_request.dart';
import 'package:proxy_care_client/features/family/domain/entities/patient.dart';

extension PatientRequestMapper on Patient {
  SavePatientRequest toSavePatientRequest() => SavePatientRequest(
    id: id,
    relation: relation,
    fullName: fullName,
    age: age,
    sex: sex,
    mobile: mobile?.e164,
    address: address,
    mobilityCategory: mobilityCategory,
    healthNotes: healthNotes,
  );
}
