import 'package:proxy_care_client/shared/models/sex.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/marital_status.dart';

/// C2 Basic information as the caretaker saves it. The contact number is
/// not part of it: the server takes it from the sign-in.
///
/// PII: every field; never log it.
final class BasicInformation {
  /// Creates the details.
  const BasicInformation({
    required this.fullName,
    required this.sex,
    required this.age,
    required this.email,
    required this.residentialAddress,
    this.occupation,
    this.maritalStatus,
  });

  /// Full name as on Aadhaar, trimmed.
  final String fullName;

  /// Sex.
  final Sex sex;

  /// Age in whole years (18–70).
  final int age;

  /// Email, trimmed and lower-cased.
  final String email;

  /// Residential address, trimmed.
  final String residentialAddress;

  /// Occupation; null when none.
  final String? occupation;

  /// Marital status; null when not given.
  final MaritalStatus? maritalStatus;

  /// Omits the PII.
  @override
  String toString() => 'BasicInformation()';
}
