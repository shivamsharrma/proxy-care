import 'package:proxy_care_client/shared/models/indian_mobile_number.dart';
import 'package:proxy_care_client/shared/models/person_name.dart';
import 'package:proxy_care_client/shared/models/sex.dart';
import 'package:proxy_care_client/features/family/domain/entities/patient.dart';
import 'package:proxy_care_client/features/family/domain/enums/mobility_category.dart';
import 'package:proxy_care_client/features/family/domain/enums/relation.dart';
import 'package:proxy_care_client/features/family/domain/rules/age_rule.dart';
import 'package:proxy_care_client/features/family/domain/rules/patient_rules.dart';

/// The Add family member form as typed, before it is validated into a
/// [Patient]. [patientId] is the member being edited; null adds a new one.
///
/// PII: holds the name, age, mobile, address and health notes; never log it.
final class FamilyMemberDraft {
  const FamilyMemberDraft({
    this.patientId,
    this.relation,
    this.fullName = '',
    this.age = '',
    this.sex,
    this.mobile = '',
    this.address = '',
    this.mobility,
    this.healthNotes = '',
  });

  final String? patientId;
  final Relation? relation;
  final String fullName;

  /// The age digits as typed.
  final String age;
  final Sex? sex;

  /// The 10 mobile digits as typed; optional.
  final String mobile;
  final String address;
  final MobilityCategory? mobility;
  final String healthNotes;

  PersonNameProblem? get fullNameProblem => PatientRules.nameProblem(fullName);

  AgeProblem? get ageProblem => PatientRules.age.problemOf(age);

  bool get isMobileInvalid => PatientRules.isMobileInvalid(mobile);

  bool get isAddressMissing => PatientRules.isAddressMissing(address);

  /// The normalized member, or null while a required field is left.
  Patient? toPatient() {
    final selectedRelation = relation;
    final selectedSex = sex;
    final selectedMobility = mobility;
    final years = PatientRules.age.parse(age);
    if (selectedRelation == null || selectedSex == null || selectedMobility == null || years == null || fullNameProblem != null || ageProblem != null || isMobileInvalid || isAddressMissing) {
      return null;
    }
    return Patient(
      id: patientId,
      relation: selectedRelation,
      fullName: PersonName.normalize(fullName),
      age: years,
      sex: selectedSex,
      mobile: IndianMobileNumber.tryParse(mobile),
      address: address.trim(),
      mobilityCategory: selectedMobility,
      healthNotes: PatientRules.healthNotesOf(healthNotes),
    );
  }

  FamilyMemberDraft copyWith({
    Relation? relation,
    bool clearRelation = false,
    String? fullName,
    String? age,
    Sex? sex,
    bool clearSex = false,
    String? mobile,
    String? address,
    MobilityCategory? mobility,
    bool clearMobility = false,
    String? healthNotes,
  }) => FamilyMemberDraft(
    patientId: patientId,
    relation: clearRelation ? null : relation ?? this.relation,
    fullName: fullName ?? this.fullName,
    age: age ?? this.age,
    sex: clearSex ? null : sex ?? this.sex,
    mobile: mobile ?? this.mobile,
    address: address ?? this.address,
    mobility: clearMobility ? null : mobility ?? this.mobility,
    healthNotes: healthNotes ?? this.healthNotes,
  );

  @override
  String toString() => 'FamilyMemberDraft()';
}
