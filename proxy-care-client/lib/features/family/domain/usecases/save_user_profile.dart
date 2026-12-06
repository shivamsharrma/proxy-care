import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/family/domain/entities/user_profile.dart';
import 'package:proxy_care_client/features/family/domain/entities/user_profile_draft.dart';
import 'package:proxy_care_client/features/family/domain/failures/user_profile_failures.dart';
import 'package:proxy_care_client/features/family/domain/repositories/user_profile_repository.dart';
import 'package:proxy_care_client/features/family/domain/usecases/user_onboarding_progress.dart';
import 'package:proxy_care_client/features/onboarding/domain/repositories/onboarding_destination_recorder.dart';

/// Saves the User's own details (04), keeping the family members already
/// linked: the first save creates the profile with no family members, a
/// later one replaces the details. Then moves the person on.
final class SaveUserProfile {
  const SaveUserProfile({required this.userProfileRepository, required this.onboardingDestinationRecorder});

  final UserProfileRepository userProfileRepository;
  final OnboardingDestinationRecorder onboardingDestinationRecorder;

  /// Saves [userProfileDraft] (the saved family members are kept) and
  /// returns the saved profile. Fails with [IncompleteInput] while a
  /// required field is left.
  Future<Result<UserProfile>> call(UserProfileDraft userProfileDraft) async {
    final userProfile = userProfileDraft.toUserProfile();
    if (userProfile == null) return const Failure(IncompleteInput());
    final saved = await userProfileRepository.fetchUserProfile();
    final result = switch (saved) {
      Failure(:final failure) => Failure<UserProfile>(failure),
      Success(value: null) => await _create(userProfile),
      Success(value: final UserProfile current) => await _update(userProfile, keeping: current),
    };
    if (result case Success(value: final savedProfile)) {
      onboardingDestinationRecorder.reached(UserOnboardingProgress.toOnboardingDestination(savedProfile));
    }
    return result;
  }

  Future<Result<UserProfile>> _create(UserProfile userProfile) async {
    final created = await userProfileRepository.createUserProfile(userProfile.withPatients(const []));
    if (created case Failure(failure: UserProfileAlreadyExists())) {
      final saved = await userProfileRepository.fetchUserProfile();
      if (saved case Success(value: final UserProfile current)) return _update(userProfile, keeping: current);
    }
    return created;
  }

  Future<Result<UserProfile>> _update(UserProfile userProfile, {required UserProfile keeping}) => userProfileRepository.updateUserProfile(userProfile.withPatients(keeping.patients));
}
