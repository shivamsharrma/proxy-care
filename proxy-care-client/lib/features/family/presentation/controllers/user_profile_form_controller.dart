import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:proxy_care_client/core/auth/authentication_state.dart';
import 'package:proxy_care_client/core/di/auth_providers.dart';
import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/shared/models/indian_mobile_number.dart';
import 'package:proxy_care_client/shared/models/person_name.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/shared/models/sex.dart';
import 'package:proxy_care_client/features/family/domain/entities/user_profile.dart';
import 'package:proxy_care_client/features/family/domain/rules/age_rule.dart';
import 'package:proxy_care_client/features/family/domain/rules/user_profile_rules.dart';
import 'package:proxy_care_client/features/family/domain/usecases/user_onboarding_progress.dart';
import 'package:proxy_care_client/features/family/family_providers.dart';
import 'package:proxy_care_client/core/utils/no_automatic_retry.dart';

/// The User profile text fields, for "show the error once the person has
/// left or cleared the field".
enum UserProfileField {
  /// Full name.
  fullName,

  /// Age.
  age,

  /// Address.
  address,
}

/// What the User profile screen (04) shows: the entered values, which
/// fields show their errors, and the save in progress or its failure.
///
/// PII: holds the name and address; never log it.
final class UserProfileFormState {
  /// Creates the state.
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

  /// The name as typed.
  final String fullName;

  /// The chosen sex, or null.
  final Sex? sex;

  /// The age digits as typed (may be empty).
  final String age;

  /// The address as typed.
  final String address;

  /// The verified number the person signed in with; read-only.
  final IndianMobileNumber? verifiedMobile;

  /// The fields the person has left or cleared: only these show errors.
  final Set<UserProfileField> visited;

  /// Whether the profile is being saved.
  final bool isSaving;

  /// Why the last save failed, or null.
  final AppFailure? saveFailure;

  /// The name error to show, or null.
  PersonNameProblem? get fullNameError => _shows(UserProfileField.fullName) ? UserProfileRules.nameProblem(fullName) : null;

  /// The age error to show, or null.
  AgeProblem? get ageError => _shows(UserProfileField.age) ? UserProfileRules.age.problemOf(age) : null;

  /// Whether to show "Enter your address".
  bool get showsAddressMissing => _shows(UserProfileField.address) && UserProfileRules.isAddressMissing(address);

  /// Every required field is filled and every value is valid.
  bool get isComplete => UserProfileRules.nameProblem(fullName) == null && sex != null && UserProfileRules.age.problemOf(age) == null && !UserProfileRules.isAddressMissing(address);

  /// Continue is enabled.
  bool get canSave => isComplete && !isSaving;

  /// The profile details to save; only valid when [isComplete].
  UserProfile toProfile() => UserProfile(
    fullName: PersonName.normalize(fullName),
    sex: sex!,
    age: UserProfileRules.age.parse(age),
    address: address.trim(),
  );

  bool _shows(UserProfileField field) => visited.contains(field);

  /// A copy with the given values changed; [saveFailure] is cleared unless
  /// passed.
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
    final saved = (await ref.read(userProfileRepositoryProvider).load()).getOrThrow();
    final mobile = _verifiedMobile();
    if (saved == null) return UserProfileFormState(verifiedMobile: mobile);
    return UserProfileFormState(
      fullName: saved.fullName,
      sex: saved.sex,
      age: saved.age?.toString() ?? '',
      address: saved.address,
      verifiedMobile: mobile,
    );
  }

  /// The name changed.
  void editFullName(String value) => _edit(UserProfileField.fullName, value, (form) => form.copyWith(fullName: value));

  /// A sex was chosen.
  void chooseSex(Sex sex) => _update((form) => form.copyWith(sex: sex));

  /// The age changed.
  void editAge(String value) => _edit(UserProfileField.age, value, (form) => form.copyWith(age: value));

  /// The address changed.
  void editAddress(String value) => _edit(UserProfileField.address, value, (form) => form.copyWith(address: value));

  /// Focus left [field]: its error shows from now on.
  void leave(UserProfileField field) => _update((form) => form.copyWith(visited: {...form.visited, field}, saveFailure: form.saveFailure));

  /// Saves the profile. Returns the saved profile when the screen should
  /// move on (the onboarding guard then lets the person reach the next
  /// step), or null when nothing was saved. After a save the form stays
  /// "saving" so a late second tap cannot save again before the screen
  /// leaves.
  Future<UserProfile?> save() async {
    final form = state.value;
    if (form == null || !form.canSave) return null;
    state = AsyncData(form.copyWith(isSaving: true));
    final result = await ref.read(saveUserProfileProvider).call(form.toProfile());
    if (!ref.mounted) return null;
    switch (result) {
      case Failure(:final failure):
        state = AsyncData(form.copyWith(saveFailure: failure));
        return null;
      case Success(value: final saved):
        ref.read(familyOnboardingRecorderProvider).reached(UserOnboardingProgress.destinationOf(saved));
        return saved;
    }
  }

  // A cleared field counts as visited, so "Enter your …" shows at once.
  void _edit(UserProfileField field, String value, UserProfileFormState Function(UserProfileFormState) change) => _update((form) {
    final changed = change(form);
    return value.isEmpty ? changed.copyWith(visited: {...changed.visited, field}) : changed;
  });

  void _update(UserProfileFormState Function(UserProfileFormState) change) {
    final form = state.value;
    if (form != null) state = AsyncData(change(form));
  }

  IndianMobileNumber? _verifiedMobile() => switch (ref.read(authenticationStateProvider)) {
    Authenticated(:final user) => IndianMobileNumber.tryParseInternational(user.phone),
    _ => null,
  };
}
