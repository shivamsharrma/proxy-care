import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/core/utils/no_automatic_retry.dart';
import 'package:proxy_care_client/shared/models/indian_mobile_number.dart';
import 'package:proxy_care_client/shared/models/person_name.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/shared/models/sex.dart';
import 'package:proxy_care_client/features/family/domain/entities/patient.dart';
import 'package:proxy_care_client/features/family/domain/entities/user_profile.dart';
import 'package:proxy_care_client/features/family/domain/enums/mobility_category.dart';
import 'package:proxy_care_client/features/family/domain/enums/relation.dart';
import 'package:proxy_care_client/features/family/domain/rules/age_rule.dart';
import 'package:proxy_care_client/features/family/domain/rules/patient_rules.dart';
import 'package:proxy_care_client/features/family/providers/family_providers.dart';
import 'package:proxy_care_client/features/family/presentation/models/family_member_field_error.dart';

/// The Add family member fields, for "show the error once the person has
/// left or cleared the field".
enum FamilyMemberField { relation, fullName, age, sex, mobile, address, mobility }

/// What the Add family member screen (05) shows: the typed values (a new
/// member, or an edit of the member in [patientId]),
/// which fields show their errors, and the save in progress or its failure.
///
/// PII: holds the member's name, mobile, address and health notes; never
/// log it.
final class FamilyMemberFormState {
  const FamilyMemberFormState({
    required this.hasFamilyMember,
    this.patientId,
    this.relation,
    this.fullName = '',
    this.age = '',
    this.sex,
    this.mobile = '',
    this.address = '',
    this.mobility,
    this.healthNotes = '',
    this.visited = const {},
    this.isSaving = false,
    this.saveFailure,
  });

  /// The member being edited; null adds a new one.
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

  /// Whether a family member was already linked when the form opened.
  final bool hasFamilyMember;

  /// The fields the person has left or cleared: only these show errors.
  final Set<FamilyMemberField> visited;

  final bool isSaving;

  /// Why the last save failed, or null.
  final AppFailure? saveFailure;

  bool get isEditing => patientId != null;

  PersonNameProblem? get _fullNameProblem => PatientRules.nameProblem(fullName);

  AgeProblem? get _ageProblem => PatientRules.age.problemOf(age);

  bool get _isMobileInvalid => PatientRules.isMobileInvalid(mobile);

  bool get _isAddressMissing => PatientRules.isAddressMissing(address);

  FamilyMemberFieldError? get relationError => _shows(FamilyMemberField.relation) && relation == null ? FamilyMemberFieldError.relationMissing : null;

  FamilyMemberFieldError? get fullNameError => switch (_shows(FamilyMemberField.fullName) ? _fullNameProblem : null) {
    null => null,
    PersonNameProblem.missing => FamilyMemberFieldError.fullNameMissing,
    PersonNameProblem.tooShort => FamilyMemberFieldError.fullNameTooShort,
    PersonNameProblem.tooLong => FamilyMemberFieldError.fullNameTooLong,
    PersonNameProblem.invalidCharacters => FamilyMemberFieldError.fullNameInvalidCharacters,
  };

  FamilyMemberFieldError? get ageError => switch (_shows(FamilyMemberField.age) ? _ageProblem : null) {
    null => null,
    AgeProblem.missing => FamilyMemberFieldError.ageMissing,
    AgeProblem.outOfRange => FamilyMemberFieldError.ageOutOfRange,
  };

  FamilyMemberFieldError? get sexError => _shows(FamilyMemberField.sex) && sex == null ? FamilyMemberFieldError.sexMissing : null;

  FamilyMemberFieldError? get mobileError => _shows(FamilyMemberField.mobile) && _isMobileInvalid ? FamilyMemberFieldError.mobileInvalid : null;

  FamilyMemberFieldError? get addressError => _shows(FamilyMemberField.address) && _isAddressMissing ? FamilyMemberFieldError.addressMissing : null;

  FamilyMemberFieldError? get mobilityError => _shows(FamilyMemberField.mobility) && mobility == null ? FamilyMemberFieldError.mobilityMissing : null;

  /// The normalized member, or null while a required field is left.
  Patient? toPatient() {
    final selectedRelation = relation;
    final selectedSex = sex;
    final selectedMobility = mobility;
    final years = PatientRules.age.parse(age);
    if (selectedRelation == null || selectedSex == null || selectedMobility == null || years == null || _fullNameProblem != null || _ageProblem != null || _isMobileInvalid || _isAddressMissing) {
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

  bool get canSave => toPatient() != null && !isSaving;

  bool _shows(FamilyMemberField familyMemberField) => visited.contains(familyMemberField);

  /// A copy with the given values changed; [saveFailure] is cleared unless passed.
  FamilyMemberFormState copyWith({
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
    Set<FamilyMemberField>? visited,
    bool? isSaving,
    AppFailure? saveFailure,
  }) => FamilyMemberFormState(
    hasFamilyMember: hasFamilyMember,
    patientId: patientId,
    relation: clearRelation ? null : relation ?? this.relation,
    fullName: fullName ?? this.fullName,
    age: age ?? this.age,
    sex: clearSex ? null : sex ?? this.sex,
    mobile: mobile ?? this.mobile,
    address: address ?? this.address,
    mobility: clearMobility ? null : mobility ?? this.mobility,
    healthNotes: healthNotes ?? this.healthNotes,
    visited: visited ?? this.visited,
    isSaving: isSaving ?? this.isSaving,
    saveFailure: saveFailure,
  );
}

/// The Add family member screen's state, for a new member (null) or the
/// member with the given patient id.
final familyMemberFormProvider = AsyncNotifierProvider.autoDispose.family<FamilyMemberFormController, FamilyMemberFormState, String?>(
  FamilyMemberFormController.new,
  retry: noAutomaticRetry,
);

/// Loads the saved profile (and the edited member), tracks the edits and
/// saves once per tap.
final class FamilyMemberFormController extends AsyncNotifier<FamilyMemberFormState> {
  FamilyMemberFormController(this.patientId);

  /// The member being edited; null when adding one.
  final String? patientId;

  @override
  Future<FamilyMemberFormState> build() async {
    final userProfile = (await ref.read(userProfileRepositoryProvider).fetchUserProfile()).getOrThrow();
    if (userProfile == null) throw const NotFoundFailure();
    final editedPatientId = patientId;
    if (editedPatientId == null) return FamilyMemberFormState(hasFamilyMember: userProfile.hasFamilyMember);
    return _editing(_patientOf(userProfile, editedPatientId), userProfile);
  }

  /// A relation was tapped: chosen, or cleared when it was already chosen.
  void toggleRelation(Relation relation) => _update(
    (familyMemberFormState) => familyMemberFormState.relation == relation
        ? familyMemberFormState.copyWith(clearRelation: true, visited: _visit(familyMemberFormState, FamilyMemberField.relation))
        : familyMemberFormState.copyWith(relation: relation),
  );

  /// A sex was tapped: chosen, or cleared when it was already chosen.
  void toggleSex(Sex sex) => _update(
    (familyMemberFormState) =>
        familyMemberFormState.sex == sex ? familyMemberFormState.copyWith(clearSex: true, visited: _visit(familyMemberFormState, FamilyMemberField.sex)) : familyMemberFormState.copyWith(sex: sex),
  );

  /// A mobility category was tapped: chosen, or cleared when it was
  /// already chosen.
  void toggleMobility(MobilityCategory mobility) => _update(
    (familyMemberFormState) => familyMemberFormState.mobility == mobility
        ? familyMemberFormState.copyWith(clearMobility: true, visited: _visit(familyMemberFormState, FamilyMemberField.mobility))
        : familyMemberFormState.copyWith(mobility: mobility),
  );

  void editFullName(String fullName) => _edit(FamilyMemberField.fullName, fullName, (familyMemberFormState) => familyMemberFormState.copyWith(fullName: fullName));

  void editAge(String age) => _edit(FamilyMemberField.age, age, (familyMemberFormState) => familyMemberFormState.copyWith(age: age));

  void editMobile(String mobile) => _update((familyMemberFormState) => familyMemberFormState.copyWith(mobile: mobile));

  void editAddress(String address) => _edit(FamilyMemberField.address, address, (familyMemberFormState) => familyMemberFormState.copyWith(address: address));

  void editHealthNotes(String healthNotes) => _update((familyMemberFormState) => familyMemberFormState.copyWith(healthNotes: healthNotes));

  /// Focus left [familyMemberField]: its error shows from now on.
  void leave(FamilyMemberField familyMemberField) =>
      _update((familyMemberFormState) => familyMemberFormState.copyWith(visited: _visit(familyMemberFormState, familyMemberField), saveFailure: familyMemberFormState.saveFailure));

  /// Saves the member. True when it was saved and the screen should move
  /// on to Family linked. After a save the form stays "saving" so a late
  /// second tap cannot add the member twice before the screen leaves.
  Future<bool> save() async {
    final familyMemberFormState = state.value;
    if (familyMemberFormState == null || !familyMemberFormState.canSave) return false;
    final patient = familyMemberFormState.toPatient();
    if (patient == null) return false;
    state = AsyncData(familyMemberFormState.copyWith(isSaving: true));
    final saveResult = await ref.read(saveFamilyMemberProvider).call(patient);
    if (!ref.mounted) return false;
    switch (saveResult) {
      case Failure(:final failure):
        state = AsyncData(familyMemberFormState.copyWith(saveFailure: failure));
        return false;
      case Success():
        return true;
    }
  }

  static FamilyMemberFormState _editing(Patient patient, UserProfile userProfile) => FamilyMemberFormState(
    hasFamilyMember: userProfile.hasFamilyMember,
    patientId: patient.id,
    relation: patient.relation,
    fullName: patient.fullName,
    age: patient.age.toString(),
    sex: patient.sex,
    mobile: patient.mobile?.digits ?? '',
    address: patient.address,
    mobility: patient.mobilityCategory,
    healthNotes: patient.healthNotes ?? '',
  );

  static Patient _patientOf(UserProfile userProfile, String patientId) {
    for (final patient in userProfile.patients) {
      if (patient.id == patientId) return patient;
    }
    throw const NotFoundFailure();
  }

  static Set<FamilyMemberField> _visit(FamilyMemberFormState familyMemberFormState, FamilyMemberField familyMemberField) => {...familyMemberFormState.visited, familyMemberField};

  // A cleared field counts as visited, so "Enter their …" shows at once.
  void _edit(FamilyMemberField familyMemberField, String enteredText, FamilyMemberFormState Function(FamilyMemberFormState) applyChange) => _update((familyMemberFormState) {
    final changedFormState = applyChange(familyMemberFormState);
    return enteredText.isEmpty ? changedFormState.copyWith(visited: _visit(changedFormState, familyMemberField)) : changedFormState;
  });

  void _update(FamilyMemberFormState Function(FamilyMemberFormState) applyChange) {
    final familyMemberFormState = state.value;
    if (familyMemberFormState != null) state = AsyncData(applyChange(familyMemberFormState));
  }
}
