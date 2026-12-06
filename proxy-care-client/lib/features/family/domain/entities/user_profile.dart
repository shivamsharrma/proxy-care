import 'package:proxy_care_client/shared/models/sex.dart';
import 'package:proxy_care_client/features/family/domain/entities/patient.dart';

/// The User app account's profile (04) with the family members linked to
/// it (05, 06), in the order they were added.
///
/// PII: never log the name or address.
final class UserProfile {
  /// Creates the profile.
  const UserProfile({
    required this.fullName,
    required this.sex,
    this.age,
    required this.address,
    this.patients = const [],
  });

  /// The User's full name, trimmed.
  final String fullName;

  /// The User's sex.
  final Sex sex;

  /// The User's age in whole years (18–120); null when not given.
  final int? age;

  /// The User's address.
  final String address;

  /// The linked family members, in the order added.
  final List<Patient> patients;

  /// Whether at least one family member is linked.
  bool get hasFamilyMember => patients.isNotEmpty;

  /// This profile's own details with [patients] as the family members.
  UserProfile withPatients(List<Patient> patients) => UserProfile(
    fullName: fullName,
    sex: sex,
    age: age,
    address: address,
    patients: patients,
  );

  /// Omits the PII.
  @override
  String toString() => 'UserProfile(${patients.length} patients)';
}
