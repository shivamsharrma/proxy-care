import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/family/domain/entities/user_profile.dart';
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

  /// Saves [userProfile] (the saved family members are kept) and returns
  /// the saved profile.
  Future<Result<UserProfile>> call(UserProfile userProfile) async {
    final fetchedUserProfileResult = await userProfileRepository.fetchUserProfile();
    final saveResult = switch (fetchedUserProfileResult) {
      Failure(:final failure) => Failure<UserProfile>(failure),
      Success(value: null) => await _create(userProfile),
      Success(value: final UserProfile savedUserProfile) => await _update(userProfile, keeping: savedUserProfile),
    };
    if (saveResult case Success(value: final savedProfile)) {
      onboardingDestinationRecorder.reached(UserOnboardingProgress.toOnboardingDestination(savedProfile));
    }
    return saveResult;
  }

  Future<Result<UserProfile>> _create(UserProfile userProfile) async {
    final createResult = await userProfileRepository.createUserProfile(userProfile.withPatients(const []));
    if (createResult case Failure(failure: UserProfileAlreadyExists())) {
      final fetchedUserProfileResult = await userProfileRepository.fetchUserProfile();
      if (fetchedUserProfileResult case Success(value: final UserProfile savedUserProfile)) return _update(userProfile, keeping: savedUserProfile);
    }
    return createResult;
  }

  Future<Result<UserProfile>> _update(UserProfile userProfile, {required UserProfile keeping}) => userProfileRepository.updateUserProfile(userProfile.withPatients(keeping.patients));
}
