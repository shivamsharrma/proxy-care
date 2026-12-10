import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:proxy_care_client/core/auth/authentication_state.dart';
import 'package:proxy_care_client/core/di/auth_providers.dart';
import 'package:proxy_care_client/features/onboarding/domain/entities/onboarding_destination.dart';
import 'package:proxy_care_client/features/onboarding/domain/repositories/onboarding_destination_recorder.dart';

/// Where the signed-in person continues; null until the session has
/// started (and again after signing out). Read by the onboarding guard.
final onboardingDestinationProvider = NotifierProvider<OnboardingDestinationController, OnboardingDestination?>(
  OnboardingDestinationController.new,
);

/// Holds the destination found by the session start, and forgets it when
/// the session ends.
final class OnboardingDestinationController extends Notifier<OnboardingDestination?> implements OnboardingDestinationRecorder {
  @override
  OnboardingDestination? build() {
    ref.listen(authenticationStateProvider, (_, next) {
      if (next is! Authenticated) state = null;
    });
    return null;
  }

  /// The person continues at [destination] (after the session start, or
  /// when an onboarding step is completed).
  @override
  void reached(OnboardingDestination destination) => state = destination;
}
