import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:proxy_care_client/core/utils/no_automatic_retry.dart';
import 'package:proxy_care_client/features/onboarding/domain/entities/onboarding_destination.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/providers/caretaker_onboarding_providers.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/usecases/caretaker_onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/controllers/kyc_progress_controller.dart';

/// The progress shown on the KYC checklist (C1). Loaded each time the
/// screen opens; a failure shows at once; retry with `ref.invalidate`.
final kycChecklistProvider = AsyncNotifierProvider.autoDispose<KycChecklistController, OnboardingProgress>(
  KycChecklistController.new,
  retry: noAutomaticRetry,
);

/// Loads the progress and records it for the KYC step guard.
final class KycChecklistController extends AsyncNotifier<OnboardingProgress> {
  @override
  Future<OnboardingProgress> build() async {
    final onboardingProgress = (await ref.read(caretakerOnboardingRepositoryProvider).fetchOnboardingProgress()).getOrThrow();
    if (!ref.mounted) return onboardingProgress;
    ref.read(kycProgressProvider.notifier).record(onboardingProgress);
    final onboardingDestination = CaretakerOnboardingProgress.toOnboardingDestination(onboardingProgress);
    if (onboardingDestination != OnboardingDestination.kycChecklist) ref.read(caretakerOnboardingRecorderProvider).reached(onboardingDestination);
    return onboardingProgress;
  }
}
