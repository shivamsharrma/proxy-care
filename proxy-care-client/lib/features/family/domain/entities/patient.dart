import 'package:proxy_care_client/shared/models/indian_mobile_number.dart';
import 'package:proxy_care_client/shared/models/sex.dart';
import 'package:proxy_care_client/features/family/domain/entities/mobility_category.dart';
import 'package:proxy_care_client/features/family/domain/entities/relation.dart';

/// A family member (patient) linked to the User's account.
///
/// PII: the name, mobile, address and health notes are never logged; only
/// [id] may appear in a route.
final class Patient {
  /// Creates the patient.
  const Patient({
    this.id,
    required this.relation,
    required this.fullName,
    required this.age,
    required this.sex,
    this.mobile,
    required this.address,
    required this.mobilityCategory,
    this.healthNotes,
  });

  /// The patient id (UUID); null for a family member not saved yet.
  final String? id;

  /// How they are related to the User.
  final Relation relation;

  /// Their full name, trimmed.
  final String fullName;

  /// Their age in whole years (0–120).
  final int age;

  /// Their sex.
  final Sex sex;

  /// Their own mobile, which receives the pickup code; null when none.
  final IndianMobileNumber? mobile;

  /// Where they live.
  final String address;

  /// How they move around.
  final MobilityCategory mobilityCategory;

  /// Anything a caretaker should know; null when none.
  final String? healthNotes;

  /// Omits the PII.
  @override
  String toString() => 'Patient($id)';
}
