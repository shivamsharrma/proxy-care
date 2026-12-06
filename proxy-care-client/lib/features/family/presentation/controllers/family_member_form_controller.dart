import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/shared/models/indian_mobile_number.dart';
import 'package:proxy_care_client/shared/models/person_name.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/shared/models/sex.dart';
import 'package:proxy_care_client/features/family/domain/entities/mobility_category.dart';
import 'package:proxy_care_client/features/family/domain/entities/patient.dart';
import 'package:proxy_care_client/features/family/domain/entities/relation.dart';
import 'package:proxy_care_client/features/family/domain/entities/user_profile.dart';
import 'package:proxy_care_client/features/family/domain/rules/age_rule.dart';
import 'package:proxy_care_client/features/family/domain/rules/patient_rules.dart';
import 'package:proxy_care_client/features/family/domain/usecases/user_onboarding_progress.dart';
import 'package:proxy_care_client/features/family/family_providers.dart';
import 'package:proxy_care_client/core/utils/no_automatic_retry.dart';

/// The Add family member fields, for "show the error once the person has
/// left or cleared the field".
enum FamilyMemberField {
  /// Relation.
  relation,

  /// Full name.
  fullName,

  /// Age.
  age,

  /// Sex.
  sex,

  /// Mobile (optional).
  mobile,

  /// Address.
  address,

  /// Mobility category.
  mobility,
}

/// What the Add family member screen (05) shows, for a new member or an
/// edit of [patientId].
///
/// PII: holds the member's name, mobile, address and health notes; never
/// log it.
final class FamilyMemberFormState {
  /// Creates the state.
  const FamilyMemberFormState({
    this.patientId,
    required this.hasFamilyMember,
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

  /// The member being edited; null when adding one.
  final String? patientId;

  /// Whether a family member was already linked when the form opened.
  final bool hasFamilyMember;

  /// The chosen relation, or null.
  final Relation? relation;

  /// The name as typed.
  final String fullName;

  /// The age digits as typed.
  final String age;

  /// The chosen sex, or null.
  final Sex? sex;

  /// The mobile digits as typed (optional).
  final String mobile;

  /// The address as typed.
  final String address;

  /// The chosen mobility category, or null.
  final MobilityCategory? mobility;

  /// The health notes as typed (optional).
  final String healthNotes;

  /// The fields the person has left or cleared: only these show errors.
  final Set<FamilyMemberField> visited;

  /// Whether the member is being saved.
  final bool isSaving;

  /// Why the last save failed, or null.
  final AppFailure? saveFailure;

  /// Whether an existing member is being edited.
  bool get isEditing => patientId != null;

  /// Whether to show "Choose how this person is related".
  bool get showsRelationMissing => _shows(FamilyMemberField.relation) && relation == null;

  /// The name error to show, or null.
  PersonNameProblem? get fullNameError => _shows(FamilyMemberField.fullName) ? PatientRules.nameProblem(fullName) : null;

  /// The age error to show, or null.
  AgeProblem? get ageError => _shows(FamilyMemberField.age) ? PatientRules.age.problemOf(age) : null;

  /// Whether to show "Choose their sex".
  bool get showsSexMissing => _shows(FamilyMemberField.sex) && sex == null;

  /// Whether to show "Enter a valid 10-digit mobile number".
  bool get showsMobileInvalid => _shows(FamilyMemberField.mobile) && PatientRules.isMobileInvalid(mobile);

  /// Whether to show "Enter their address".
  bool get showsAddressMissing => _shows(FamilyMemberField.address) && PatientRules.isAddressMissing(address);

  /// Whether to show "Choose how they move around".
  bool get showsMobilityMissing => _shows(FamilyMemberField.mobility) && mobility == null;

  /// Every required field is filled and every value is valid.
  bool get isComplete =>
      relation != null &&
      PatientRules.nameProblem(fullName) == null &&
      PatientRules.age.problemOf(age) == null &&
      sex != null &&
      !PatientRules.isMobileInvalid(mobile) &&
      !PatientRules.isAddressMissing(address) &&
      mobility != null;

  /// Save family member is enabled.
  bool get canSave => isComplete && !isSaving;

  /// The member to save; only valid when [isComplete].
  Patient toPatient() => Patient(
    id: patientId,
    relation: relation!,
    fullName: PersonName.normalize(fullName),
    age: PatientRules.age.parse(age)!,
    sex: sex!,
    mobile: IndianMobileNumber.tryParse(mobile),
    address: address.trim(),
    mobilityCategory: mobility!,
    healthNotes: PatientRules.healthNotesOf(healthNotes),
  );

  bool _shows(FamilyMemberField field) => visited.contains(field);

  /// A copy with the given values changed; [saveFailure] is cleared unless
  /// passed. The `clear…` flags empty a choice.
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
    patientId: patientId,
    hasFamilyMember: hasFamilyMember,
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
  /// Creates the controller for [patientId] (null adds a member).
  FamilyMemberFormController(this.patientId);

  /// The member being edited; null when adding one.
  final String? patientId;

  @override
  Future<FamilyMemberFormState> build() async {
    final saved = (await ref.read(userProfileRepositoryProvider).load()).getOrThrow();
    if (saved == null) throw const NotFoundFailure();
    final id = patientId;
    if (id == null) return FamilyMemberFormState(hasFamilyMember: saved.hasFamilyMember);
    return _editing(_patientOf(saved, id), saved);
  }

  /// A relation was tapped: chosen, or cleared when it was already chosen.
  void toggleRelation(Relation relation) => _update(
    (form) => form.relation == relation ? form.copyWith(clearRelation: true, visited: _visit(form, FamilyMemberField.relation)) : form.copyWith(relation: relation),
  );

  /// A sex was tapped: chosen, or cleared when it was already chosen.
  void toggleSex(Sex sex) => _update(
    (form) => form.sex == sex ? form.copyWith(clearSex: true, visited: _visit(form, FamilyMemberField.sex)) : form.copyWith(sex: sex),
  );

  /// A mobility category was tapped: chosen, or cleared when it was
  /// already chosen.
  void toggleMobility(MobilityCategory mobility) => _update(
    (form) => form.mobility == mobility ? form.copyWith(clearMobility: true, visited: _visit(form, FamilyMemberField.mobility)) : form.copyWith(mobility: mobility),
  );

  /// The name changed.
  void editFullName(String value) => _edit(FamilyMemberField.fullName, value, (form) => form.copyWith(fullName: value));

  /// The age changed.
  void editAge(String value) => _edit(FamilyMemberField.age, value, (form) => form.copyWith(age: value));

  /// The mobile changed.
  void editMobile(String value) => _update((form) => form.copyWith(mobile: value));

  /// The address changed.
  void editAddress(String value) => _edit(FamilyMemberField.address, value, (form) => form.copyWith(address: value));

  /// The health notes changed.
  void editHealthNotes(String value) => _update((form) => form.copyWith(healthNotes: value));

  /// Focus left [field]: its error shows from now on.
  void leave(FamilyMemberField field) => _update((form) => form.copyWith(visited: _visit(form, field), saveFailure: form.saveFailure));

  /// Saves the member. True when it was saved and the screen should move
  /// on to Family linked. After a save the form stays "saving" so a late
  /// second tap cannot add the member twice before the screen leaves.
  Future<bool> save() async {
    final form = state.value;
    if (form == null || !form.canSave) return false;
    state = AsyncData(form.copyWith(isSaving: true));
    final result = await ref.read(saveFamilyMemberProvider).call(form.toPatient());
    if (!ref.mounted) return false;
    switch (result) {
      case Failure(:final failure):
        state = AsyncData(form.copyWith(saveFailure: failure));
        return false;
      case Success(value: final saved):
        ref.read(familyOnboardingRecorderProvider).reached(UserOnboardingProgress.destinationOf(saved));
        return true;
    }
  }

  static FamilyMemberFormState _editing(Patient patient, UserProfile saved) => FamilyMemberFormState(
    patientId: patient.id,
    hasFamilyMember: saved.hasFamilyMember,
    relation: patient.relation,
    fullName: patient.fullName,
    age: patient.age.toString(),
    sex: patient.sex,
    mobile: patient.mobile?.digits ?? '',
    address: patient.address,
    mobility: patient.mobilityCategory,
    healthNotes: patient.healthNotes ?? '',
  );

  static Patient _patientOf(UserProfile saved, String id) {
    for (final patient in saved.patients) {
      if (patient.id == id) return patient;
    }
    throw const NotFoundFailure();
  }

  static Set<FamilyMemberField> _visit(FamilyMemberFormState form, FamilyMemberField field) => {...form.visited, field};

  // A cleared field counts as visited, so "Enter their …" shows at once.
  void _edit(FamilyMemberField field, String value, FamilyMemberFormState Function(FamilyMemberFormState) change) => _update((form) {
    final changed = change(form);
    return value.isEmpty ? changed.copyWith(visited: _visit(changed, field)) : changed;
  });

  void _update(FamilyMemberFormState Function(FamilyMemberFormState) change) {
    final form = state.value;
    if (form != null) state = AsyncData(change(form));
  }
}
