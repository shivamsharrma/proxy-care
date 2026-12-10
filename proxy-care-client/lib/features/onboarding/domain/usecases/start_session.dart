import 'package:proxy_care_client/core/auth/authorization/authorization.dart';
import 'package:proxy_care_client/shared/models/app_language.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/onboarding/domain/entities/onboarding_destination.dart';
import 'package:proxy_care_client/features/onboarding/domain/repositories/profile_repository.dart';
import 'package:proxy_care_client/features/onboarding/domain/repositories/role_onboarding_progress.dart';

/// Starts a signed-in session in this app: registers the app's [role] with
/// the chosen language (adding it to an account that holds only the other
/// role), then finds where the person continues.
final class StartSession {
  const StartSession({
    required this.profileRepository,
    required this.roleOnboardingProgress,
    required this.role,
  });

  final ProfileRepository profileRepository;

  final RoleOnboardingProgress roleOnboardingProgress;

  /// The role this app signs up as.
  final Role role;

  /// Where the person continues, after registering [role] and [language].
  Future<Result<OnboardingDestination>> call(AppLanguage language) async {
    final updateProfileResult = await profileRepository.updateProfile(role, language);
    if (updateProfileResult case Failure(:final failure)) return Failure(failure);
    return roleOnboardingProgress.nextDestination();
  }
}
