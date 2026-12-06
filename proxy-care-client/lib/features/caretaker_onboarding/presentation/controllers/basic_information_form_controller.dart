import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/core/utils/no_automatic_retry.dart';
import 'package:proxy_care_client/shared/models/indian_mobile_number.dart';
import 'package:proxy_care_client/shared/models/person_name.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/shared/models/sex.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/caretaker_onboarding_providers.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/basic_information_draft.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/caretaker_details.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/marital_status.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/failures/caretaker_onboarding_failures.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/rules/basic_information_rules.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/controllers/kyc_progress_controller.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/models/basic_information_field_error.dart';

/// The Basic information text fields, for "show the error once the person
/// has left or cleared the field".
enum BasicInformationField { fullName, age, email, address }

/// What the Basic information screen (C2) shows: the typed [draft], which
/// fields show their errors, and the save in progress or its failure.
///
/// PII: holds the name, age, email and address; never log it.
final class BasicInformationFormState {
  const BasicInformationFormState({
    this.contactNumber,
    this.draft = const BasicInformationDraft(),
    this.visited = const {},
    this.isEmailInUse = false,
    this.isSaving = false,
    this.saveFailure,
  });

  /// The number the caretaker signed in with; read-only.
  final IndianMobileNumber? contactNumber;

  final BasicInformationDraft draft;

  /// The fields the person has left or cleared: only these show errors.
  final Set<BasicInformationField> visited;

  /// Whether the server said another caretaker uses the email.
  final bool isEmailInUse;

  final bool isSaving;

  /// Why the last save failed (other than the email in use), or null.
  final AppFailure? saveFailure;

  BasicInformationFieldError? get fullNameError => switch (_shows(BasicInformationField.fullName) ? draft.fullNameProblem : null) {
    null => null,
    PersonNameProblem.missing => BasicInformationFieldError.fullNameMissing,
    PersonNameProblem.tooShort => BasicInformationFieldError.fullNameTooShort,
    PersonNameProblem.tooLong => BasicInformationFieldError.fullNameTooLong,
    PersonNameProblem.invalidCharacters => BasicInformationFieldError.fullNameInvalidCharacters,
  };

  BasicInformationFieldError? get ageError => switch (_shows(BasicInformationField.age) ? draft.ageProblem : null) {
    null => null,
    CaretakerAgeProblem.missing => BasicInformationFieldError.ageMissing,
    CaretakerAgeProblem.underage => BasicInformationFieldError.ageUnderage,
    CaretakerAgeProblem.outOfRange => BasicInformationFieldError.ageOutOfRange,
  };

  /// An email the server rejected shows as in use, even before the field is left.
  BasicInformationFieldError? get emailError => switch (_shows(BasicInformationField.email) ? draft.emailProblem : null) {
    EmailProblem.missing => BasicInformationFieldError.emailMissing,
    EmailProblem.invalid => BasicInformationFieldError.emailInvalid,
    null => isEmailInUse ? BasicInformationFieldError.emailInUse : null,
  };

  BasicInformationFieldError? get addressError => _shows(BasicInformationField.address) && draft.isAddressMissing ? BasicInformationFieldError.addressMissing : null;

  int get requiredFieldsLeft => draft.requiredFieldsLeft(isEmailRejected: isEmailInUse);

  bool get canSave => requiredFieldsLeft == 0 && !isSaving;

  bool _shows(BasicInformationField field) => visited.contains(field);

  /// A copy with the given values changed; [saveFailure] is cleared unless passed.
  BasicInformationFormState copyWith({
    BasicInformationDraft? draft,
    Set<BasicInformationField>? visited,
    bool? isEmailInUse,
    bool? isSaving,
    AppFailure? saveFailure,
  }) => BasicInformationFormState(
    contactNumber: contactNumber,
    draft: draft ?? this.draft,
    visited: visited ?? this.visited,
    isEmailInUse: isEmailInUse ?? this.isEmailInUse,
    isSaving: isSaving ?? this.isSaving,
    saveFailure: saveFailure,
  );
}

/// The Basic information screen's state: the saved details pre-fill it.
/// Discarded when the screen closes (back saves nothing).
final basicInformationFormProvider = AsyncNotifierProvider.autoDispose<BasicInformationFormController, BasicInformationFormState>(
  BasicInformationFormController.new,
  retry: noAutomaticRetry,
);

/// Loads the saved details, tracks the edits and saves once per tap.
final class BasicInformationFormController extends AsyncNotifier<BasicInformationFormState> {
  @override
  Future<BasicInformationFormState> build() async {
    final caretakerDetails = (await ref.read(caretakerOnboardingRepositoryProvider).fetchCaretakerDetails()).getOrThrow();
    return _prefilled(caretakerDetails);
  }

  void editFullName(String value) => _edit(BasicInformationField.fullName, value, (form) => form.copyWith(draft: form.draft.copyWith(fullName: value)));

  void chooseSex(Sex sex) => _update((form) => form.copyWith(draft: form.draft.copyWith(sex: sex)));

  void editAge(String value) => _edit(BasicInformationField.age, value, (form) => form.copyWith(draft: form.draft.copyWith(age: value)));

  /// The email changed; an "in use" error is cleared.
  void editEmail(String value) => _edit(
    BasicInformationField.email,
    value,
    (form) => form.copyWith(draft: form.draft.copyWith(email: value), isEmailInUse: false),
  );

  void editAddress(String value) => _edit(BasicInformationField.address, value, (form) => form.copyWith(draft: form.draft.copyWith(address: value)));

  void editOccupation(String value) => _update((form) => form.copyWith(draft: form.draft.copyWith(occupation: value)));

  /// A marital status was tapped: chosen, or cleared when it was already
  /// chosen (it is optional).
  void toggleMaritalStatus(MaritalStatus maritalStatus) => _update(
    (form) => form.copyWith(
      draft: form.draft.maritalStatus == maritalStatus ? form.draft.copyWith(clearMaritalStatus: true) : form.draft.copyWith(maritalStatus: maritalStatus),
    ),
  );

  /// Focus left [field]: its error shows from now on.
  void leave(BasicInformationField field) => _update((form) => form.copyWith(visited: {...form.visited, field}, saveFailure: form.saveFailure));

  /// Saves the details. Returns the new progress when the screen should
  /// move on, or null when nothing was saved. After a save the form stays
  /// "saving" so a late second tap cannot save again before it leaves.
  Future<OnboardingProgress?> save() async {
    final form = state.value;
    if (form == null || !form.canSave) return null;
    state = AsyncData(form.copyWith(isSaving: true));
    final result = await ref.read(saveBasicInformationProvider).call(form.draft);
    if (!ref.mounted) return null;
    switch (result) {
      case Failure(failure: EmailAlreadyInUse()):
        state = AsyncData(form.copyWith(isEmailInUse: true, visited: {...form.visited, BasicInformationField.email}));
        return null;
      case Failure(:final failure):
        state = AsyncData(form.copyWith(saveFailure: failure));
        return null;
      case Success(value: final onboardingProgress):
        ref.read(kycProgressProvider.notifier).record(onboardingProgress);
        return onboardingProgress;
    }
  }

  static BasicInformationFormState _prefilled(CaretakerDetails caretakerDetails) => BasicInformationFormState(
    contactNumber: caretakerDetails.contactNumber,
    draft: BasicInformationDraft(
      fullName: caretakerDetails.fullName ?? '',
      sex: caretakerDetails.sex,
      age: caretakerDetails.age?.toString() ?? '',
      email: caretakerDetails.email ?? '',
      address: caretakerDetails.residentialAddress ?? '',
      occupation: caretakerDetails.occupation ?? '',
      maritalStatus: caretakerDetails.maritalStatus,
    ),
  );

  // A cleared field counts as visited, so "Enter your …" shows at once.
  void _edit(BasicInformationField field, String value, BasicInformationFormState Function(BasicInformationFormState) change) => _update((form) {
    final changed = change(form);
    return value.isEmpty ? changed.copyWith(visited: {...changed.visited, field}) : changed;
  });

  void _update(BasicInformationFormState Function(BasicInformationFormState) change) {
    final form = state.value;
    if (form != null) state = AsyncData(change(form));
  }
}
