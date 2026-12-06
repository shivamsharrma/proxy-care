import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/onboarding/domain/entities/onboarding_destination.dart';
import 'package:proxy_care_client/features/onboarding/domain/repositories/role_onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/repositories/caretaker_onboarding_repository.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/caretaker_status.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/kyc_application_status.dart';

/// The Caretaker app's onboarding progress: approved → Home; blocked,
/// submitted or reviewed → Under review; otherwise the KYC checklist.
final class CaretakerOnboardingProgress implements RoleOnboardingProgress {
  const CaretakerOnboardingProgress(this.caretakerOnboardingRepository);

  final CaretakerOnboardingRepository caretakerOnboardingRepository;

  @override
  Future<Result<OnboardingDestination>> nextDestination() async => (await caretakerOnboardingRepository.fetchOnboardingProgress()).map(toOnboardingDestination);

  /// Where a caretaker with [onboardingProgress] continues. A rejected application
  /// stays SUBMITTED, so it lands on Under review too. BLOCKED is not
  /// specified; Under review is the plan's proposal (OQ-10).
  static OnboardingDestination toOnboardingDestination(OnboardingProgress onboardingProgress) {
    if (onboardingProgress.status == CaretakerStatus.ACTIVE) return OnboardingDestination.caretakerHome;
    if (onboardingProgress.status == CaretakerStatus.BLOCKED) return OnboardingDestination.underReview;
    return switch (onboardingProgress.applicationStatus) {
      KycApplicationStatus.SUBMITTED || KycApplicationStatus.COMPLETED => OnboardingDestination.underReview,
      KycApplicationStatus.IN_PROGRESS => OnboardingDestination.kycChecklist,
    };
  }
}
