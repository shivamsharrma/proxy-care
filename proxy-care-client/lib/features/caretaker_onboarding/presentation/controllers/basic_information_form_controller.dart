import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/core/utils/no_automatic_retry.dart';
import 'package:proxy_care_client/shared/models/indian_mobile_number.dart';
import 'package:proxy_care_client/shared/models/person_name.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/shared/models/sex.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/caretaker_onboarding_providers.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/basic_information.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/caretaker_details.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/marital_status.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/failures/caretaker_onboarding_failures.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/rules/basic_information_rules.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/controllers/kyc_progress_controller.dart';

/// The Basic information text fields, for "show the error once the person
/// has left or cleared the field".
enum BasicInformationField {
  /// Full name.
  fullName,

  /// Age.
  age,

  /// Email.
  email,

  /// Residential address.
  address,
}

/// What the Basic information screen (C2) shows.
///
/// PII: holds the name, age, email and address; never log it.
final class BasicInformationFormState {
  /// Creates the state.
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

  /// The name as typed.
  final String fullName;

  /// The chosen sex, or null.
  final Sex? sex;

  /// The age digits as typed.
  final String age;

  /// The email as typed.
  final String email;

  /// The residential address as typed.
  final String address;

  /// The occupation as typed (optional).
  final String occupation;

  /// The chosen marital status (optional).
  final MaritalStatus? maritalStatus;

  /// The fields the person has left or cleared: only these show errors.
  final Set<BasicInformationField> visited;

  /// Whether the server said another caretaker uses [email].
  final bool isEmailInUse;

  /// Whether the details are being saved.
  final bool isSaving;

  /// Why the last save failed (other than the email in use), or null.
  final AppFailure? saveFailure;

  /// The name error to show, or null.
  PersonNameProblem? get fullNameError => _shows(BasicInformationField.fullName) ? BasicInformationRules.nameProblem(fullName) : null;

  /// The age error to show, or null.
  CaretakerAgeProblem? get ageError => _shows(BasicInformationField.age) ? BasicInformationRules.ageProblem(age) : null;

  /// The email error to show, or null.
  EmailProblem? get emailError => _shows(BasicInformationField.email) ? BasicInformationRules.emailProblem(email) : null;

  /// Whether to show "Enter your residential address".
  bool get showsAddressMissing => _shows(BasicInformationField.address) && BasicInformationRules.isAddressMissing(address);

  /// How many required fields are still empty or invalid.
  int get requiredFieldsLeft => [
    BasicInformationRules.nameProblem(fullName) != null,
    sex == null,
    BasicInformationRules.ageProblem(age) != null,
    BasicInformationRules.emailProblem(email) != null || isEmailInUse,
    BasicInformationRules.isAddressMissing(address),
  ].where((left) => left).length;

  /// Save and continue is enabled.
  bool get canSave => requiredFieldsLeft == 0 && !isSaving;

  /// The details to save; only valid when [requiredFieldsLeft] is 0.
  BasicInformation toInformation() => BasicInformation(
    fullName: PersonName.normalize(fullName),
    sex: sex!,
    age: int.parse(age),
    email: BasicInformationRules.normalizeEmail(email),
    residentialAddress: address.trim(),
    occupation: BasicInformationRules.occupationOf(occupation),
    maritalStatus: maritalStatus,
  );

  bool _shows(BasicInformationField field) => visited.contains(field);

  /// A copy with the given values changed; [saveFailure] is cleared unless
  /// passed.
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
    final saved = (await ref.read(caretakerOnboardingRepositoryProvider).details()).getOrThrow();
    return _prefilled(saved);
  }

  /// The name changed.
  void editFullName(String value) => _edit(BasicInformationField.fullName, value, (form) => form.copyWith(fullName: value));

  /// A sex was chosen.
  void chooseSex(Sex sex) => _update((form) => form.copyWith(sex: sex));

  /// The age changed.
  void editAge(String value) => _edit(BasicInformationField.age, value, (form) => form.copyWith(age: value));

  /// The email changed; an "in use" error is cleared.
  void editEmail(String value) => _edit(BasicInformationField.email, value, (form) => form.copyWith(email: value, isEmailInUse: false));

  /// The address changed.
  void editAddress(String value) => _edit(BasicInformationField.address, value, (form) => form.copyWith(address: value));

  /// The occupation changed.
  void editOccupation(String value) => _update((form) => form.copyWith(occupation: value));

  /// A marital status was tapped: chosen, or cleared when it was already
  /// chosen (it is optional).
  void toggleMaritalStatus(MaritalStatus status) => _update(
    (form) => form.maritalStatus == status ? form.copyWith(clearMaritalStatus: true) : form.copyWith(maritalStatus: status),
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
    final result = await ref.read(caretakerOnboardingRepositoryProvider).saveBasicInformation(form.toInformation());
    if (!ref.mounted) return null;
    switch (result) {
      case Failure(failure: ConflictFailure(code: CaretakerErrorCodes.emailAlreadyInUse)):
        state = AsyncData(form.copyWith(isEmailInUse: true, visited: {...form.visited, BasicInformationField.email}));
        return null;
      case Failure(:final failure):
        state = AsyncData(form.copyWith(saveFailure: failure));
        return null;
      case Success(value: final progress):
        ref.read(kycProgressProvider.notifier).record(progress);
        return progress;
    }
  }

  static BasicInformationFormState _prefilled(CaretakerDetails saved) => BasicInformationFormState(
    contactNumber: saved.contactNumber,
    fullName: saved.fullName ?? '',
    sex: saved.sex,
    age: saved.age?.toString() ?? '',
    email: saved.email ?? '',
    address: saved.residentialAddress ?? '',
    occupation: saved.occupation ?? '',
    maritalStatus: saved.maritalStatus,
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
