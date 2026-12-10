import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/onboarding/domain/entities/onboarding_destination.dart';

/// How far the signed-in person is in this app's onboarding. Each app
/// provides its own (the User app from its user profile, the Caretaker app
/// from its KYC progress).
abstract interface class RoleOnboardingProgress {
  /// Where the person continues.
  Future<Result<OnboardingDestination>> nextDestination();
}
