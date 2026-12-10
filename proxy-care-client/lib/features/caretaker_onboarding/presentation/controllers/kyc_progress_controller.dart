import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:proxy_care_client/core/auth/authentication_state.dart';
import 'package:proxy_care_client/core/di/auth_providers.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/onboarding_progress.dart';

/// The caretaker's latest known onboarding progress, or null when not
/// loaded yet (and again after signing out). Read by the KYC step guard;
/// each caretaker screen records what it loads or saves.
final kycProgressProvider = NotifierProvider<KycProgressController, OnboardingProgress?>(
  KycProgressController.new,
);

/// Holds the latest progress and forgets it when the session ends.
final class KycProgressController extends Notifier<OnboardingProgress?> {
  @override
  OnboardingProgress? build() {
    ref.listen(authenticationStateProvider, (_, next) {
      if (next is! Authenticated) state = null;
    });
    return null;
  }

  /// The server answered with [progress].
  void record(OnboardingProgress progress) => state = progress;

  /// The progress changed in a way the app did not read back (the payout
  /// account was submitted); the next screen loads it again.
  void forget() => state = null;
}
