import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:proxy_care_client/core/di/lifecycle_providers.dart';
import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/core/lifecycle/app_lifecycle.dart';
import 'package:proxy_care_client/core/utils/no_automatic_retry.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/onboarding/domain/entities/onboarding_destination.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/caretaker_onboarding_providers.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/failures/caretaker_onboarding_failures.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/usecases/caretaker_onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/controllers/kyc_progress_controller.dart';

/// What the Under review screen (C6) shows: the progress, and a
/// reschedule in flight or its failure.
final class UnderReviewState {
  const UnderReviewState({
    required this.progress,
    this.isRescheduling = false,
    this.isCallTimeInPast = false,
    this.rescheduleFailure,
  });

  /// The latest progress.
  final OnboardingProgress progress;

  /// Whether a new call time is being saved.
  final bool isRescheduling;

  /// Whether to show "Choose a time in the future" under the call time.
  final bool isCallTimeInPast;

  /// Why the last reschedule failed (other than the time), or null.
  final AppFailure? rescheduleFailure;
}

/// The Under review screen's state. Loaded when the screen opens, again
/// when the app returns to the foreground and on pull-to-refresh; never
/// polled on a timer. A failure shows at once; retry with
/// `ref.invalidate`.
final underReviewProvider = AsyncNotifierProvider.autoDispose<UnderReviewController, UnderReviewState>(
  UnderReviewController.new,
  retry: noAutomaticRetry,
);

/// Loads the status and moves the video KYC call.
final class UnderReviewController extends AsyncNotifier<UnderReviewState> {
  @override
  Future<UnderReviewState> build() async {
    ref.listen(appLifecyclePhaseProvider, (previous, next) {
      if (next == AppLifecyclePhase.foreground && previous != AppLifecyclePhase.foreground) unawaited(refresh());
    });
    return UnderReviewState(progress: await _load());
  }

  /// Loads the status again, keeping the current one on screen meanwhile
  /// (a failed refresh keeps it too).
  Future<void> refresh() async {
    final result = await ref.read(caretakerOnboardingRepositoryProvider).fetchOnboardingProgress();
    if (!ref.mounted) return;
    if (result case Success(value: final progress)) {
      _record(progress);
      state = AsyncData(UnderReviewState(progress: progress));
    } else if (!state.hasValue) {
      ref.invalidateSelf();
    }
  }

  /// Moves the call to [callAt]. True when it moved.
  Future<bool> reschedule(DateTime callAt) async {
    final current = state.value;
    if (current == null || current.isRescheduling) return false;
    state = AsyncData(UnderReviewState(progress: current.progress, isRescheduling: true));
    final result = await ref.read(caretakerOnboardingRepositoryProvider).rescheduleCall(callAt);
    if (!ref.mounted) return false;
    switch (result) {
      case Failure(failure: VkycTimeInPast()):
        state = AsyncData(UnderReviewState(progress: current.progress, isCallTimeInPast: true));
        return false;
      case Failure(:final failure):
        state = AsyncData(UnderReviewState(progress: current.progress, rescheduleFailure: failure));
        return false;
      case Success(value: final progress):
        _record(progress);
        state = AsyncData(UnderReviewState(progress: progress));
        return true;
    }
  }

  Future<OnboardingProgress> _load() async {
    final progress = (await ref.read(caretakerOnboardingRepositoryProvider).fetchOnboardingProgress()).getOrThrow();
    if (ref.mounted) _record(progress);
    return progress;
  }

  /// Keeps the step guard and the onboarding destination up to date (an
  /// approved caretaker moves on to Home).
  void _record(OnboardingProgress progress) {
    ref.read(kycProgressProvider.notifier).record(progress);
    final destination = CaretakerOnboardingProgress.toOnboardingDestination(progress);
    if (destination != OnboardingDestination.underReview) ref.read(caretakerOnboardingRecorderProvider).reached(destination);
  }
}
