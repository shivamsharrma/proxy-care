import 'package:go_router/go_router.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/router/route_access.dart';
import 'package:proxy_care_client/core/router/route_definition.dart';
import 'package:proxy_care_client/core/router/route_module.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/screens/basic_information_screen.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/screens/caretaker_placeholder_screen.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/screens/kyc_checklist_screen.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/screens/payout_account_screen.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/screens/photo_identity_screen.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/screens/under_review_screen.dart';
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

  /// Where a caretaker with [progress] continues after saving a step: the
  /// current step's screen, Under review once submitted, otherwise the
  /// checklist (OQ-12: a re-saved earlier step goes to the current one).
  static String locationAfterSave(OnboardingProgress progress) {
    if (progress.isSubmitted) return underReview.location();
    final current = progress.currentStep;
    return (current == null ? null : locationOfStep(current)) ?? checklist.location();
  }

  /// Whether [path] is the checklist or one of its step screens.
  static bool isChecklistPath(String path) => path == checklist.fullPath || path.startsWith('${checklist.fullPath}/');
}

/// The Caretaker app's onboarding screens and the home placeholder.
final class CaretakerOnboardingRouteModule extends RouteModule {
  const CaretakerOnboardingRouteModule();

  @override
  String get name => 'caretakerOnboarding';

  @override
  List<RouteBase> buildRoutes(RouteBuildContext context) => [
    CaretakerOnboardingRoutes.checklist.route(builder: (_, _) => const KycChecklistScreen()),
    CaretakerOnboardingRoutes.basicInformation.route(builder: (_, _) => const BasicInformationScreen()),
    CaretakerOnboardingRoutes.photoIdentity.route(builder: (_, _) => const PhotoIdentityScreen()),
    CaretakerOnboardingRoutes.payoutAccount.route(builder: (_, _) => const PayoutAccountScreen()),
    CaretakerOnboardingRoutes.underReview.route(builder: (_, _) => const UnderReviewScreen()),
    CaretakerOnboardingRoutes.home.route(
      builder: (context, _) => CaretakerPlaceholderScreen(title: AppLocalizations.of(context).caretakerHomePlaceholderTitle),
    ),
  ];
}
