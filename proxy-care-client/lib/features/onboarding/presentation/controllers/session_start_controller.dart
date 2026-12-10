import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:proxy_care_client/core/di/locale_providers.dart';
import 'package:proxy_care_client/core/utils/no_automatic_retry.dart';
import 'package:proxy_care_client/features/onboarding/domain/entities/onboarding_destination.dart';
import 'package:proxy_care_client/features/onboarding/providers/onboarding_providers.dart';
import 'package:proxy_care_client/features/onboarding/presentation/controllers/onboarding_destination_controller.dart';

/// Starts the session: registers this app's role and the chosen language,
/// then finds where the person continues. A failure is shown at once (no
/// automatic retry); retry with `ref.invalidate`.
final sessionStartControllerProvider = AsyncNotifierProvider.autoDispose<SessionStartController, OnboardingDestination>(
  SessionStartController.new,
  retry: noAutomaticRetry,
);

/// Runs `StartSession` and records the destination for the guard.
final class SessionStartController extends AsyncNotifier<OnboardingDestination> {
  @override
  Future<OnboardingDestination> build() async {
    final language = await ref.read(appLanguageProvider.future);
    final startSessionResult = await ref.read(startSessionProvider).call(language);
    final onboardingDestination = startSessionResult.getOrThrow();
    if (ref.mounted) ref.read(onboardingDestinationProvider.notifier).reached(onboardingDestination);
    return onboardingDestination;
  }
}
