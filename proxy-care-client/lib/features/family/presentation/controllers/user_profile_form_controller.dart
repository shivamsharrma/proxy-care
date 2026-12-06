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
import 'package:proxy_care_client/features/family/domain/entities/user_profile_draft.dart';
import 'package:proxy_care_client/features/family/family_providers.dart';
import 'package:proxy_care_client/features/family/presentation/models/user_profile_field_error.dart';

/// The User profile text fields, for "show the error once the person has
/// left or cleared the field".
enum UserProfileField { fullName, age, address }

/// What the User profile screen (04) shows: the typed [draft], which
/// fields show their errors, and the save in progress or its failure.
///
/// PII: holds the name and address; never log it.
final class UserProfileFormState {
  const UserProfileFormState({
    this.draft = const UserProfileDraft(),
    this.verifiedMobile,
    this.visited = const {},
    this.isSaving = false,
    this.saveFailure,
  });

  final UserProfileDraft draft;

  /// The verified number the person signed in with; read-only.
  final IndianMobileNumber? verifiedMobile;

  /// The fields the person has left or cleared: only these show errors.
  final Set<UserProfileField> visited;

  final bool isSaving;

  /// Why the last save failed, or null.
  final AppFailure? saveFailure;

  UserProfileFieldError? get fullNameError => switch (_shows(UserProfileField.fullName) ? draft.fullNameProblem : null) {
    null => null,
    PersonNameProblem.missing => UserProfileFieldError.fullNameMissing,
    PersonNameProblem.tooShort => UserProfileFieldError.fullNameTooShort,
    PersonNameProblem.tooLong => UserProfileFieldError.fullNameTooLong,
    PersonNameProblem.invalidCharacters => UserProfileFieldError.fullNameInvalidCharacters,
  };

  /// The age is optional, so its only problem is the range.
  UserProfileFieldError? get ageError => _shows(UserProfileField.age) && draft.ageProblem != null ? UserProfileFieldError.ageOutOfRange : null;

  UserProfileFieldError? get addressError => _shows(UserProfileField.address) && draft.isAddressMissing ? UserProfileFieldError.addressMissing : null;

  bool get canSave => draft.toUserProfile() != null && !isSaving;

  bool _shows(UserProfileField field) => visited.contains(field);

  /// A copy with the given values changed; [saveFailure] is cleared unless passed.
  UserProfileFormState copyWith({
    UserProfileDraft? draft,
    Set<UserProfileField>? visited,
    bool? isSaving,
    AppFailure? saveFailure,
  }) => UserProfileFormState(
    draft: draft ?? this.draft,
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
      draft: UserProfileDraft(
        fullName: userProfile.fullName,
        sex: userProfile.sex,
        age: userProfile.age?.toString() ?? '',
        address: userProfile.address,
      ),
      verifiedMobile: verifiedMobile,
    );
  }

  void editFullName(String value) => _edit(UserProfileField.fullName, value, (form) => form.copyWith(draft: form.draft.copyWith(fullName: value)));

  void chooseSex(Sex sex) => _update((form) => form.copyWith(draft: form.draft.copyWith(sex: sex)));

  void editAge(String value) => _edit(UserProfileField.age, value, (form) => form.copyWith(draft: form.draft.copyWith(age: value)));

  void editAddress(String value) => _edit(UserProfileField.address, value, (form) => form.copyWith(draft: form.draft.copyWith(address: value)));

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
    final result = await ref.read(saveUserProfileProvider).call(form.draft);
    if (!ref.mounted) return null;
    switch (result) {
      case Failure(:final failure):
        state = AsyncData(form.copyWith(saveFailure: failure));
        return null;
      case Success(value: final savedUserProfile):
        return savedUserProfile;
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
