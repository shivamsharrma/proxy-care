import 'package:proxy_care_client/core/router/route_access.dart';
import 'package:proxy_care_client/core/router/route_definition.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/kyc_step.dart';

/// The Caretaker app's onboarding and home routes. No PII travels in a
/// path. The step screens sit under the checklist's path, so the
/// onboarding guard treats them as part of the checklist; the KYC step
/// guard decides which of them are open.
abstract final class CaretakerOnboardingRoutes {
  /// C1 KYC checklist.
  static const checklist = RouteDefinition(
    name: 'caretakerOnboarding.checklist',
    path: '/caretaker/onboarding',
    access: AuthenticatedAccess(),
  );

  /// C2 Basic information.
  static const basicInformation = RouteDefinition(
    name: 'caretakerOnboarding.basicInformation',
    path: '/caretaker/onboarding/basic-information',
    access: AuthenticatedAccess(),
  );

  /// C4 Photo & identity check.
  static const photoIdentity = RouteDefinition(
    name: 'caretakerOnboarding.photoIdentity',
    path: '/caretaker/onboarding/photo-identity',
    access: AuthenticatedAccess(),
  );

  /// C5 Payout account.
  static const payoutAccount = RouteDefinition(
    name: 'caretakerOnboarding.payoutAccount',
    path: '/caretaker/onboarding/payout',
    access: AuthenticatedAccess(),
  );

  /// C6 Under review.
  static const underReview = RouteDefinition(
    name: 'caretakerOnboarding.underReview',
    path: '/caretaker/under-review',
    access: AuthenticatedAccess(),
  );

  /// P1 Home (owned by `service-booking` later).
  static const home = RouteDefinition(
    name: 'caretakerOnboarding.home',
    path: '/caretaker/home',
    access: AuthenticatedAccess(),
  );

  /// The step screens, by step.
  static const _stepRoutes = {
    KycStep.BASIC_INFORMATION: basicInformation,
    KycStep.PHOTO_AND_VIDEO_KYC: photoIdentity,
    KycStep.PAYOUT_ACCOUNT: payoutAccount,
  };

  /// The location of [step]'s screen, or null for a step with no screen
  /// (the mobile number is done at sign-in).
  static String? locationOfStep(KycStep step) => _stepRoutes[step]?.location();

  /// The step whose screen is at [path], or null.
  static KycStep? stepOf(String path) {
    for (final MapEntry(key: step, value: route) in _stepRoutes.entries) {
      if (route.fullPath == path) return step;
    }
    return null;
  }

  /// Where a caretaker with [onboardingProgress] continues after saving a step: the
  /// current step's screen, Under review once submitted, otherwise the
  /// checklist (OQ-12: a re-saved earlier step goes to the current one).
  static String locationAfterSave(OnboardingProgress onboardingProgress) {
    if (onboardingProgress.isSubmitted) return underReview.location();
    final currentStep = onboardingProgress.currentStep;
    return (currentStep == null ? null : locationOfStep(currentStep)) ?? checklist.location();
  }

  /// Whether [path] is the checklist or one of its step screens.
  static bool isChecklistPath(String path) => path == checklist.fullPath || path.startsWith('${checklist.fullPath}/');
}
