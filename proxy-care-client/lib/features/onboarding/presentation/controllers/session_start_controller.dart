import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/locale_providers.dart';
import '../../../../core/utils/no_automatic_retry.dart';
import '../../domain/entities/onboarding_destination.dart';
import '../../onboarding_providers.dart';
import 'onboarding_destination_controller.dart';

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
    final result = await ref.read(startSessionProvider).call(language);
    final destination = result.getOrThrow();
    if (ref.mounted) ref.read(onboardingDestinationProvider.notifier).reached(destination);
    return destination;
  }
}
