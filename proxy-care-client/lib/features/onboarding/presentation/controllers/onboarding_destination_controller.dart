import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/authentication_state.dart';
import '../../../../core/di/auth_providers.dart';
import '../../domain/entities/onboarding_destination.dart';
import '../../domain/repositories/onboarding_destination_recorder.dart';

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
