import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/core/utils/no_automatic_retry.dart';
import 'package:proxy_care_client/shared/models/person_name.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/shared/models/sex.dart';
import 'package:proxy_care_client/features/family/domain/entities/family_member_draft.dart';
import 'package:proxy_care_client/features/family/domain/entities/patient.dart';
import 'package:proxy_care_client/features/family/domain/entities/user_profile.dart';
import 'package:proxy_care_client/features/family/domain/enums/mobility_category.dart';
import 'package:proxy_care_client/features/family/domain/enums/relation.dart';
import 'package:proxy_care_client/features/family/domain/rules/age_rule.dart';
import 'package:proxy_care_client/features/family/family_providers.dart';
import 'package:proxy_care_client/features/family/presentation/models/family_member_field_error.dart';

/// The Add family member fields, for "show the error once the person has
/// left or cleared the field".
enum FamilyMemberField { relation, fullName, age, sex, mobile, address, mobility }

/// What the Add family member screen (05) shows: the typed [draft] (a new
/// member, or an edit of the member in [FamilyMemberDraft.patientId]),
/// which fields show their errors, and the save in progress or its failure.
///
/// PII: holds the member's name, mobile, address and health notes; never
/// log it.
final class FamilyMemberFormState {
  const FamilyMemberFormState({
    required this.draft,
    required this.hasFamilyMember,
    this.visited = const {},
    this.isSaving = false,
    this.saveFailure,
  });

  final FamilyMemberDraft draft;

  /// Whether a family member was already linked when the form opened.
  final bool hasFamilyMember;

  /// The fields the person has left or cleared: only these show errors.
  final Set<FamilyMemberField> visited;

  final bool isSaving;

  /// Why the last save failed, or null.
  final AppFailure? saveFailure;

  bool get isEditing => draft.patientId != null;

  FamilyMemberFieldError? get relationError => _shows(FamilyMemberField.relation) && draft.relation == null ? FamilyMemberFieldError.relationMissing : null;

  FamilyMemberFieldError? get fullNameError => switch (_shows(FamilyMemberField.fullName) ? draft.fullNameProblem : null) {
    null => null,
    PersonNameProblem.missing => FamilyMemberFieldError.fullNameMissing,
    PersonNameProblem.tooShort => FamilyMemberFieldError.fullNameTooShort,
    PersonNameProblem.tooLong => FamilyMemberFieldError.fullNameTooLong,
    PersonNameProblem.invalidCharacters => FamilyMemberFieldError.fullNameInvalidCharacters,
  };

  FamilyMemberFieldError? get ageError => switch (_shows(FamilyMemberField.age) ? draft.ageProblem : null) {
    null => null,
    AgeProblem.missing => FamilyMemberFieldError.ageMissing,
    AgeProblem.outOfRange => FamilyMemberFieldError.ageOutOfRange,
  };

  FamilyMemberFieldError? get sexError => _shows(FamilyMemberField.sex) && draft.sex == null ? FamilyMemberFieldError.sexMissing : null;

  FamilyMemberFieldError? get mobileError => _shows(FamilyMemberField.mobile) && draft.isMobileInvalid ? FamilyMemberFieldError.mobileInvalid : null;

  FamilyMemberFieldError? get addressError => _shows(FamilyMemberField.address) && draft.isAddressMissing ? FamilyMemberFieldError.addressMissing : null;

  FamilyMemberFieldError? get mobilityError => _shows(FamilyMemberField.mobility) && draft.mobility == null ? FamilyMemberFieldError.mobilityMissing : null;

  bool get canSave => draft.toPatient() != null && !isSaving;

  bool _shows(FamilyMemberField field) => visited.contains(field);

  /// A copy with the given values changed; [saveFailure] is cleared unless passed.
  FamilyMemberFormState copyWith({
    FamilyMemberDraft? draft,
    Set<FamilyMemberField>? visited,
    bool? isSaving,
    AppFailure? saveFailure,
  }) => FamilyMemberFormState(
    draft: draft ?? this.draft,
    hasFamilyMember: hasFamilyMember,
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
    final id = patientId;
    if (id == null) return FamilyMemberFormState(draft: const FamilyMemberDraft(), hasFamilyMember: userProfile.hasFamilyMember);
    return _editing(_patientOf(userProfile, id), userProfile);
  }

  /// A relation was tapped: chosen, or cleared when it was already chosen.
  void toggleRelation(Relation relation) => _update(
    (form) => form.draft.relation == relation
        ? form.copyWith(draft: form.draft.copyWith(clearRelation: true), visited: _visit(form, FamilyMemberField.relation))
        : form.copyWith(draft: form.draft.copyWith(relation: relation)),
  );

  /// A sex was tapped: chosen, or cleared when it was already chosen.
  void toggleSex(Sex sex) => _update(
    (form) => form.draft.sex == sex ? form.copyWith(draft: form.draft.copyWith(clearSex: true), visited: _visit(form, FamilyMemberField.sex)) : form.copyWith(draft: form.draft.copyWith(sex: sex)),
  );

  /// A mobility category was tapped: chosen, or cleared when it was
  /// already chosen.
  void toggleMobility(MobilityCategory mobility) => _update(
    (form) => form.draft.mobility == mobility
        ? form.copyWith(draft: form.draft.copyWith(clearMobility: true), visited: _visit(form, FamilyMemberField.mobility))
        : form.copyWith(draft: form.draft.copyWith(mobility: mobility)),
  );

  void editFullName(String value) => _edit(FamilyMemberField.fullName, value, (form) => form.copyWith(draft: form.draft.copyWith(fullName: value)));

  void editAge(String value) => _edit(FamilyMemberField.age, value, (form) => form.copyWith(draft: form.draft.copyWith(age: value)));

  void editMobile(String value) => _update((form) => form.copyWith(draft: form.draft.copyWith(mobile: value)));

  void editAddress(String value) => _edit(FamilyMemberField.address, value, (form) => form.copyWith(draft: form.draft.copyWith(address: value)));

  void editHealthNotes(String value) => _update((form) => form.copyWith(draft: form.draft.copyWith(healthNotes: value)));

  /// Focus left [field]: its error shows from now on.
  void leave(FamilyMemberField field) => _update((form) => form.copyWith(visited: _visit(form, field), saveFailure: form.saveFailure));

  /// Saves the member. True when it was saved and the screen should move
  /// on to Family linked. After a save the form stays "saving" so a late
  /// second tap cannot add the member twice before the screen leaves.
  Future<bool> save() async {
    final form = state.value;
    if (form == null || !form.canSave) return false;
    state = AsyncData(form.copyWith(isSaving: true));
    final result = await ref.read(saveFamilyMemberProvider).call(form.draft);
    if (!ref.mounted) return false;
    switch (result) {
      case Failure(:final failure):
        state = AsyncData(form.copyWith(saveFailure: failure));
        return false;
      case Success():
        return true;
    }
  }

  static FamilyMemberFormState _editing(Patient patient, UserProfile userProfile) => FamilyMemberFormState(
    draft: FamilyMemberDraft(
      patientId: patient.id,
      relation: patient.relation,
      fullName: patient.fullName,
      age: patient.age.toString(),
      sex: patient.sex,
      mobile: patient.mobile?.digits ?? '',
      address: patient.address,
      mobility: patient.mobilityCategory,
      healthNotes: patient.healthNotes ?? '',
    ),
    hasFamilyMember: userProfile.hasFamilyMember,
  );

  static Patient _patientOf(UserProfile userProfile, String id) {
    for (final patient in userProfile.patients) {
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
