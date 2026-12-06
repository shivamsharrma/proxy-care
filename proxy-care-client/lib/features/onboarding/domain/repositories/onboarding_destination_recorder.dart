import 'package:proxy_care_client/features/onboarding/domain/entities/onboarding_destination.dart';

/// Records that the signed-in person has moved on in onboarding, so the
/// onboarding guard lets them open the next screen. Each app's onboarding
/// screens call it after a step is saved.
abstract interface class OnboardingDestinationRecorder {
  /// The person now continues at [destination].
  void reached(OnboardingDestination destination);
}
