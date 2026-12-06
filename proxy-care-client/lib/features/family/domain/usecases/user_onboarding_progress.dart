import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/onboarding/domain/entities/onboarding_destination.dart';
import 'package:proxy_care_client/features/onboarding/domain/repositories/role_onboarding_progress.dart';
import 'package:proxy_care_client/features/family/domain/entities/user_profile.dart';
import 'package:proxy_care_client/features/family/domain/repositories/user_profile_repository.dart';

/// The User app's onboarding progress: no profile → User profile; no
/// family member → Add family member; otherwise Home (onboarding is
/// complete once a profile has at least one family member).
final class UserOnboardingProgress implements RoleOnboardingProgress {
  /// Creates the progress over [profiles].
  const UserOnboardingProgress(this.profiles);

  /// The User app profile.
  final UserProfileRepository profiles;

  @override
  Future<Result<OnboardingDestination>> nextDestination() async => (await profiles.load()).map(destinationOf);

  /// Where a person with [profile] continues.
  static OnboardingDestination destinationOf(UserProfile? profile) {
    if (profile == null) return OnboardingDestination.userProfile;
    if (!profile.hasFamilyMember) return OnboardingDestination.addFamilyMember;
    return OnboardingDestination.userHome;
  }
}
