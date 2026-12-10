import 'package:proxy_care_client/core/auth/authentication_state.dart';
import 'package:proxy_care_client/core/router/route_guards.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/routes/caretaker_onboarding_routes.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/caretaker_status.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/kyc_step.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/kyc_step_state.dart';

/// Keeps a caretaker on the KYC steps they may open, from the latest known
/// progress. Pure: it reads the progress when asked and never navigates.
///
/// - Submitted (or decided) applications cannot reopen the checklist or
///   its forms: they go to Under review (Home once active). The one
///   exception is Payout account while the bank check failed ("Update
///   bank details").
/// - In progress: a step still "To do" goes to the checklist.
/// - Unknown progress (not loaded yet): allowed; the screen loads it.
///
/// A UX boundary only: the server checks every step.
final class KycStepGuard implements RouteGuard {
  const KycStepGuard({required this.progress});

  /// The latest known progress, or null.
  final OnboardingProgress? Function() progress;

  @override
  String? redirect(RouteRequest request) {
    final onboardingProgress = progress();
    if (request.authentication is! Authenticated || onboardingProgress == null) return null;
    final path = request.uri.path;
    if (!CaretakerOnboardingRoutes.isChecklistPath(path)) return null;
    final step = CaretakerOnboardingRoutes.stepOf(path);
    if (onboardingProgress.isSubmitted) return _afterSubmit(onboardingProgress, step);
    if (step != null && onboardingProgress.stateOf(step) == KycStepState.TODO) return CaretakerOnboardingRoutes.checklist.fullPath;
    return null;
  }

  static String? _afterSubmit(OnboardingProgress onboardingProgress, KycStep? step) {
    if (step == KycStep.PAYOUT_ACCOUNT && onboardingProgress.canUpdateBankDetails) return null;
    if (onboardingProgress.status == CaretakerStatus.ACTIVE) return CaretakerOnboardingRoutes.home.fullPath;
    return CaretakerOnboardingRoutes.underReview.fullPath;
  }
}
