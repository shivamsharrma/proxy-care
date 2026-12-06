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
  /// Creates the use case.
  const StartSession({
    required this.profiles,
    required this.progress,
    required this.role,
  });

  /// The account profile.
  final ProfileRepository profiles;

  /// This app's onboarding progress.
  final RoleOnboardingProgress progress;

  /// The role this app signs up as.
  final Role role;

  /// Where the person continues, after registering [role] and [language].
  Future<Result<OnboardingDestination>> call(AppLanguage language) async {
    final registered = await profiles.registerRole(role, language);
    if (registered case Failure(:final failure)) return Failure(failure);
    return progress.nextDestination();
  }
}
