import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/core/utils/no_automatic_retry.dart';
import 'package:proxy_care_client/shared/models/indian_mobile_number.dart';
import 'package:proxy_care_client/shared/models/person_name.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/shared/models/sex.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/providers/caretaker_onboarding_providers.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/basic_information.dart';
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

/// What the Basic information screen (C2) shows: the typed values, which
/// fields show their errors, and the save in progress or its failure.
///
/// PII: holds the name, age, email and address; never log it.
final class BasicInformationFormState {
  const BasicInformationFormState({
    this.contactNumber,
    this.fullName = '',
    this.sex,
    this.age = '',
    this.email = '',
    this.address = '',
    this.occupation = '',
    this.maritalStatus,
    this.visited = const {},
    this.isEmailInUse = false,
    this.isSaving = false,
    this.saveFailure,
  });

  /// The number the caretaker signed in with; read-only.
  final IndianMobileNumber? contactNumber;

  final String fullName;
  final Sex? sex;

  /// The age digits as typed.
  final String age;
  final String email;
  final String address;
  final String occupation;
  final MaritalStatus? maritalStatus;

  /// The fields the person has left or cleared: only these show errors.
  final Set<BasicInformationField> visited;

  /// Whether the server said another caretaker uses the email.
  final bool isEmailInUse;

  final bool isSaving;

  /// Why the last save failed (other than the email in use), or null.
  final AppFailure? saveFailure;

  PersonNameProblem? get _fullNameProblem => BasicInformationRules.nameProblem(fullName);

  CaretakerAgeProblem? get _ageProblem => BasicInformationRules.ageProblem(age);

  EmailProblem? get _emailProblem => BasicInformationRules.emailProblem(email);

  bool get _isAddressMissing => BasicInformationRules.isAddressMissing(address);

  BasicInformationFieldError? get fullNameError => switch (_shows(BasicInformationField.fullName) ? _fullNameProblem : null) {
    null => null,
    PersonNameProblem.missing => BasicInformationFieldError.fullNameMissing,
    PersonNameProblem.tooShort => BasicInformationFieldError.fullNameTooShort,
    PersonNameProblem.tooLong => BasicInformationFieldError.fullNameTooLong,
    PersonNameProblem.invalidCharacters => BasicInformationFieldError.fullNameInvalidCharacters,
  };

  BasicInformationFieldError? get ageError => switch (_shows(BasicInformationField.age) ? _ageProblem : null) {
    null => null,
    CaretakerAgeProblem.missing => BasicInformationFieldError.ageMissing,
    CaretakerAgeProblem.underage => BasicInformationFieldError.ageUnderage,
    CaretakerAgeProblem.outOfRange => BasicInformationFieldError.ageOutOfRange,
  };

  /// An email the server rejected shows as in use, even before the field is left.
  BasicInformationFieldError? get emailError => switch (_shows(BasicInformationField.email) ? _emailProblem : null) {
    EmailProblem.missing => BasicInformationFieldError.emailMissing,
    EmailProblem.invalid => BasicInformationFieldError.emailInvalid,
    null => isEmailInUse ? BasicInformationFieldError.emailInUse : null,
  };

  BasicInformationFieldError? get addressError => _shows(BasicInformationField.address) && _isAddressMissing ? BasicInformationFieldError.addressMissing : null;

  /// How many required fields are still empty or invalid. An email another
  /// caretaker uses counts as invalid.
  int get requiredFieldsLeft => [
    _fullNameProblem != null,
    sex == null,
    _ageProblem != null,
    _emailProblem != null || isEmailInUse,
    _isAddressMissing,
  ].where((isLeft) => isLeft).length;

  bool get canSave => requiredFieldsLeft == 0 && !isSaving;

  /// The normalized details, or null while a required field is left.
  BasicInformation? toBasicInformation() {
    final selectedSex = sex;
    if (requiredFieldsLeft > 0 || selectedSex == null) return null;
    return BasicInformation(
      fullName: PersonName.normalize(fullName),
      sex: selectedSex,
      age: int.parse(age),
      email: BasicInformationRules.normalizeEmail(email),
      residentialAddress: address.trim(),
      occupation: BasicInformationRules.occupationOf(occupation),
      maritalStatus: maritalStatus,
    );
  }

  bool _shows(BasicInformationField basicInformationField) => visited.contains(basicInformationField);

  /// A copy with the given values changed; [saveFailure] is cleared unless passed.
  BasicInformationFormState copyWith({
    String? fullName,
    Sex? sex,
    String? age,
    String? email,
    String? address,
    String? occupation,
    MaritalStatus? maritalStatus,
    bool clearMaritalStatus = false,
    Set<BasicInformationField>? visited,
    bool? isEmailInUse,
    bool? isSaving,
    AppFailure? saveFailure,
  }) => BasicInformationFormState(
    contactNumber: contactNumber,
    fullName: fullName ?? this.fullName,
    sex: sex ?? this.sex,
    age: age ?? this.age,
    email: email ?? this.email,
    address: address ?? this.address,
    occupation: occupation ?? this.occupation,
    maritalStatus: clearMaritalStatus ? null : maritalStatus ?? this.maritalStatus,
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

  void editFullName(String fullName) => _edit(BasicInformationField.fullName, fullName, (basicInformationFormState) => basicInformationFormState.copyWith(fullName: fullName));

  void chooseSex(Sex sex) => _update((basicInformationFormState) => basicInformationFormState.copyWith(sex: sex));

  void editAge(String age) => _edit(BasicInformationField.age, age, (basicInformationFormState) => basicInformationFormState.copyWith(age: age));

  /// The email changed; an "in use" error is cleared.
  void editEmail(String email) => _edit(
    BasicInformationField.email,
    email,
    (basicInformationFormState) => basicInformationFormState.copyWith(email: email, isEmailInUse: false),
  );

  void editAddress(String address) => _edit(BasicInformationField.address, address, (basicInformationFormState) => basicInformationFormState.copyWith(address: address));

  void editOccupation(String occupation) => _update((basicInformationFormState) => basicInformationFormState.copyWith(occupation: occupation));

  /// A marital status was tapped: chosen, or cleared when it was already
  /// chosen (it is optional).
  void toggleMaritalStatus(MaritalStatus maritalStatus) => _update(
    (basicInformationFormState) =>
        basicInformationFormState.maritalStatus == maritalStatus ? basicInformationFormState.copyWith(clearMaritalStatus: true) : basicInformationFormState.copyWith(maritalStatus: maritalStatus),
  );

  /// Focus left [basicInformationField]: its error shows from now on.
  void leave(BasicInformationField basicInformationField) => _update(
    (basicInformationFormState) => basicInformationFormState.copyWith(visited: {...basicInformationFormState.visited, basicInformationField}, saveFailure: basicInformationFormState.saveFailure),
  );

  /// Saves the details. Returns the new progress when the screen should
  /// move on, or null when nothing was saved. After a save the form stays
  /// "saving" so a late second tap cannot save again before it leaves.
  Future<OnboardingProgress?> save() async {
    final basicInformationFormState = state.value;
    if (basicInformationFormState == null || !basicInformationFormState.canSave) return null;
    final basicInformation = basicInformationFormState.toBasicInformation();
    if (basicInformation == null) return null;
    state = AsyncData(basicInformationFormState.copyWith(isSaving: true));
    final saveResult = await ref.read(caretakerOnboardingRepositoryProvider).saveBasicInformation(basicInformation);
    if (!ref.mounted) return null;
    switch (saveResult) {
      case Failure(failure: EmailAlreadyInUse()):
        state = AsyncData(basicInformationFormState.copyWith(isEmailInUse: true, visited: {...basicInformationFormState.visited, BasicInformationField.email}));
        return null;
      case Failure(:final failure):
        state = AsyncData(basicInformationFormState.copyWith(saveFailure: failure));
        return null;
      case Success(value: final onboardingProgress):
        ref.read(kycProgressProvider.notifier).record(onboardingProgress);
        return onboardingProgress;
    }
  }

  static BasicInformationFormState _prefilled(CaretakerDetails caretakerDetails) => BasicInformationFormState(
    contactNumber: caretakerDetails.contactNumber,
    fullName: caretakerDetails.fullName ?? '',
    sex: caretakerDetails.sex,
    age: caretakerDetails.age?.toString() ?? '',
    email: caretakerDetails.email ?? '',
    address: caretakerDetails.residentialAddress ?? '',
    occupation: caretakerDetails.occupation ?? '',
    maritalStatus: caretakerDetails.maritalStatus,
  );

  // A cleared field counts as visited, so "Enter your …" shows at once.
  void _edit(BasicInformationField basicInformationField, String enteredText, BasicInformationFormState Function(BasicInformationFormState) applyChange) => _update((basicInformationFormState) {
    final changedFormState = applyChange(basicInformationFormState);
    return enteredText.isEmpty ? changedFormState.copyWith(visited: {...changedFormState.visited, basicInformationField}) : changedFormState;
  });

  void _update(BasicInformationFormState Function(BasicInformationFormState) applyChange) {
    final basicInformationFormState = state.value;
    if (basicInformationFormState != null) state = AsyncData(applyChange(basicInformationFormState));
  }
}
