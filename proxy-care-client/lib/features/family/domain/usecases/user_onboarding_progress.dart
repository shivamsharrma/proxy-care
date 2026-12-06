import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/onboarding/domain/entities/onboarding_destination.dart';
import 'package:proxy_care_client/features/onboarding/domain/repositories/role_onboarding_progress.dart';
import 'package:proxy_care_client/features/family/domain/entities/user_profile.dart';
import 'package:proxy_care_client/features/family/domain/repositories/user_profile_repository.dart';

/// The User app's onboarding progress: no profile → User profile; no
/// family member → Add family member; otherwise Home (onboarding is
/// complete once a profile has at least one family member).
final class UserOnboardingProgress implements RoleOnboardingProgress {
  const UserOnboardingProgress(this.userProfileRepository);

  final UserProfileRepository userProfileRepository;

  @override
  Future<Result<OnboardingDestination>> nextDestination() async => (await userProfileRepository.fetchUserProfile()).map(toOnboardingDestination);

  /// Where a person with [userProfile] continues.
  static OnboardingDestination toOnboardingDestination(UserProfile? userProfile) {
    if (userProfile == null) return OnboardingDestination.userProfile;
    if (!userProfile.hasFamilyMember) return OnboardingDestination.addFamilyMember;
    return OnboardingDestination.userHome;
  }
}
