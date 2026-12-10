import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:proxy_care_client/core/auth/authentication_state.dart';
import 'package:proxy_care_client/core/di/auth_providers.dart';
import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/core/utils/no_automatic_retry.dart';
import 'package:proxy_care_client/shared/models/indian_mobile_number.dart';
import 'package:proxy_care_client/shared/models/person_name.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/shared/models/sex.dart';
import 'package:proxy_care_client/features/family/domain/entities/user_profile.dart';
import 'package:proxy_care_client/features/family/domain/rules/age_rule.dart';
import 'package:proxy_care_client/features/family/domain/rules/user_profile_rules.dart';
import 'package:proxy_care_client/features/family/providers/family_providers.dart';
import 'package:proxy_care_client/features/family/presentation/models/user_profile_field_error.dart';

/// The User profile text fields, for "show the error once the person has
/// left or cleared the field".
enum UserProfileField { fullName, age, address }

/// What the User profile screen (04) shows: the typed values, which
/// fields show their errors, and the save in progress or its failure.
///
/// PII: holds the name and address; never log it.
final class UserProfileFormState {
  const UserProfileFormState({
    this.fullName = '',
    this.sex,
    this.age = '',
    this.address = '',
    this.verifiedMobile,
    this.visited = const {},
    this.isSaving = false,
    this.saveFailure,
  });

  final String fullName;
  final Sex? sex;

  /// The age digits as typed; optional.
  final String age;
  final String address;

  /// The verified number the person signed in with; read-only.
  final IndianMobileNumber? verifiedMobile;

  /// The fields the person has left or cleared: only these show errors.
  final Set<UserProfileField> visited;

  final bool isSaving;

  /// Why the last save failed, or null.
  final AppFailure? saveFailure;

  PersonNameProblem? get _fullNameProblem => UserProfileRules.nameProblem(fullName);

  AgeProblem? get _ageProblem => UserProfileRules.age.problemOf(age);

  bool get _isAddressMissing => UserProfileRules.isAddressMissing(address);

  UserProfileFieldError? get fullNameError => switch (_shows(UserProfileField.fullName) ? _fullNameProblem : null) {
    null => null,
    PersonNameProblem.missing => UserProfileFieldError.fullNameMissing,
    PersonNameProblem.tooShort => UserProfileFieldError.fullNameTooShort,
    PersonNameProblem.tooLong => UserProfileFieldError.fullNameTooLong,
    PersonNameProblem.invalidCharacters => UserProfileFieldError.fullNameInvalidCharacters,
  };

  /// The age is optional, so its only problem is the range.
  UserProfileFieldError? get ageError => _shows(UserProfileField.age) && _ageProblem != null ? UserProfileFieldError.ageOutOfRange : null;

  UserProfileFieldError? get addressError => _shows(UserProfileField.address) && _isAddressMissing ? UserProfileFieldError.addressMissing : null;

  /// The normalized profile, or null while a required field is left.
  UserProfile? toUserProfile() {
    final selectedSex = sex;
    if (_fullNameProblem != null || selectedSex == null || _ageProblem != null || _isAddressMissing) return null;
    return UserProfile(fullName: PersonName.normalize(fullName), sex: selectedSex, age: UserProfileRules.age.parse(age), address: address.trim());
  }

  bool get canSave => toUserProfile() != null && !isSaving;

  bool _shows(UserProfileField userProfileField) => visited.contains(userProfileField);

  /// A copy with the given values changed; [saveFailure] is cleared unless passed.
  UserProfileFormState copyWith({
    String? fullName,
    Sex? sex,
    String? age,
    String? address,
    Set<UserProfileField>? visited,
    bool? isSaving,
    AppFailure? saveFailure,
  }) => UserProfileFormState(
    fullName: fullName ?? this.fullName,
    sex: sex ?? this.sex,
    age: age ?? this.age,
    address: address ?? this.address,
    verifiedMobile: verifiedMobile,
    visited: visited ?? this.visited,
    isSaving: isSaving ?? this.isSaving,
    saveFailure: saveFailure,
  );
}

/// The User profile screen's state: the saved profile pre-fills the form.
final userProfileFormProvider = AsyncNotifierProvider.autoDispose<UserProfileFormController, UserProfileFormState>(
  UserProfileFormController.new,
  retry: noAutomaticRetry,
);

/// Loads the saved profile, tracks the edits and saves once per tap.
final class UserProfileFormController extends AsyncNotifier<UserProfileFormState> {
  @override
  Future<UserProfileFormState> build() async {
    final userProfile = (await ref.read(userProfileRepositoryProvider).fetchUserProfile()).getOrThrow();
    final verifiedMobile = _verifiedMobile();
    if (userProfile == null) return UserProfileFormState(verifiedMobile: verifiedMobile);
    return UserProfileFormState(
      fullName: userProfile.fullName,
      sex: userProfile.sex,
      age: userProfile.age?.toString() ?? '',
      address: userProfile.address,
      verifiedMobile: verifiedMobile,
    );
  }

  void editFullName(String fullName) => _edit(UserProfileField.fullName, fullName, (userProfileFormState) => userProfileFormState.copyWith(fullName: fullName));

  void chooseSex(Sex sex) => _update((userProfileFormState) => userProfileFormState.copyWith(sex: sex));

  void editAge(String age) => _edit(UserProfileField.age, age, (userProfileFormState) => userProfileFormState.copyWith(age: age));

  void editAddress(String address) => _edit(UserProfileField.address, address, (userProfileFormState) => userProfileFormState.copyWith(address: address));

  /// Focus left [userProfileField]: its error shows from now on.
  void leave(UserProfileField userProfileField) =>
      _update((userProfileFormState) => userProfileFormState.copyWith(visited: {...userProfileFormState.visited, userProfileField}, saveFailure: userProfileFormState.saveFailure));

  /// Saves the profile. Returns the saved profile when the screen should
  /// move on (the onboarding guard then lets the person reach the next
  /// step), or null when nothing was saved. After a save the form stays
  /// "saving" so a late second tap cannot save again before the screen
  /// leaves.
  Future<UserProfile?> save() async {
    final userProfileFormState = state.value;
    if (userProfileFormState == null || !userProfileFormState.canSave) return null;
    final userProfile = userProfileFormState.toUserProfile();
    if (userProfile == null) return null;
    state = AsyncData(userProfileFormState.copyWith(isSaving: true));
    final saveResult = await ref.read(saveUserProfileProvider).call(userProfile);
    if (!ref.mounted) return null;
    switch (saveResult) {
      case Failure(:final failure):
        state = AsyncData(userProfileFormState.copyWith(saveFailure: failure));
        return null;
      case Success(value: final savedUserProfile):
        return savedUserProfile;
    }
  }

  // A cleared field counts as visited, so "Enter your …" shows at once.
  void _edit(UserProfileField userProfileField, String enteredText, UserProfileFormState Function(UserProfileFormState) applyChange) => _update((userProfileFormState) {
    final changedFormState = applyChange(userProfileFormState);
    return enteredText.isEmpty ? changedFormState.copyWith(visited: {...changedFormState.visited, userProfileField}) : changedFormState;
  });

  void _update(UserProfileFormState Function(UserProfileFormState) applyChange) {
    final userProfileFormState = state.value;
    if (userProfileFormState != null) state = AsyncData(applyChange(userProfileFormState));
  }

  IndianMobileNumber? _verifiedMobile() => switch (ref.read(authenticationStateProvider)) {
    Authenticated(:final user) => IndianMobileNumber.tryParseInternational(user.phone),
    _ => null,
  };
}
