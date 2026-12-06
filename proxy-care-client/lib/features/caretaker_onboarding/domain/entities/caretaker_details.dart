import 'package:proxy_care_client/shared/models/indian_mobile_number.dart';
import 'package:proxy_care_client/shared/models/sex.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/marital_status.dart';

/// The caretaker's saved details (`GET /caretakers/me`): the signed-in
/// contact number and the C2 fields, each null until C2 is saved.
///
/// PII: never log it.
final class CaretakerDetails {
  const CaretakerDetails({
    this.contactNumber,
    this.fullName,
    this.sex,
    this.age,
    this.email,
    this.residentialAddress,
    this.occupation,
    this.maritalStatus,
  });

  /// The number the caretaker signed in with; null if unreadable.
  final IndianMobileNumber? contactNumber;

  /// Full name as on Aadhaar.
  final String? fullName;

  final Sex? sex;

  /// Age in whole years.
  final int? age;

  final String? email;

  final String? residentialAddress;

  final String? occupation;

  final MaritalStatus? maritalStatus;

  /// Omits the PII.
  @override
  String toString() => 'CaretakerDetails()';
}
