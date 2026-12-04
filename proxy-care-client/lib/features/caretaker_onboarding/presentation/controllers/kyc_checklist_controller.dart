import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/no_automatic_retry.dart';
import '../../../onboarding/domain/entities/onboarding_destination.dart';
import '../../caretaker_onboarding_providers.dart';
import '../../domain/entities/onboarding_progress.dart';
import '../../domain/usecases/caretaker_onboarding_progress.dart';
import 'kyc_progress_controller.dart';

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
    final progress = (await ref.read(caretakerOnboardingRepositoryProvider).progress()).getOrThrow();
    if (!ref.mounted) return progress;
    ref.read(kycProgressProvider.notifier).record(progress);
    final destination = CaretakerOnboardingProgress.destinationOf(progress);
    if (destination != OnboardingDestination.kycChecklist) ref.read(caretakerOnboardingRecorderProvider).reached(destination);
    return progress;
  }
}
