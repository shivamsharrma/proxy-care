import '../../../../shared/models/result.dart';
import '../../../onboarding/domain/entities/onboarding_destination.dart';
import '../../../onboarding/domain/repositories/role_onboarding_progress.dart';
import '../entities/onboarding_progress.dart';
import '../repositories/caretaker_onboarding_repository.dart';

/// The Caretaker app's onboarding progress: approved → Home; blocked,
/// submitted or reviewed → Under review; otherwise the KYC checklist.
final class CaretakerOnboardingProgress implements RoleOnboardingProgress {
  /// Creates the progress over [onboarding].
  const CaretakerOnboardingProgress(this.onboarding);

  /// The caretaker's onboarding.
  final CaretakerOnboardingRepository onboarding;

  @override
  Future<Result<OnboardingDestination>> nextDestination() async => (await onboarding.progress()).map(destinationOf);

  /// Where a caretaker with [progress] continues. A rejected application
  /// stays SUBMITTED, so it lands on Under review too. BLOCKED is not
  /// specified; Under review is the plan's proposal (OQ-10).
  static OnboardingDestination destinationOf(OnboardingProgress progress) {
    if (progress.status == CaretakerStatus.active) return OnboardingDestination.caretakerHome;
    if (progress.status == CaretakerStatus.blocked) return OnboardingDestination.underReview;
    return switch (progress.applicationStatus) {
      KycApplicationStatus.submitted || KycApplicationStatus.completed => OnboardingDestination.underReview,
      KycApplicationStatus.inProgress || KycApplicationStatus.unknown => OnboardingDestination.kycChecklist,
    };
  }
}
