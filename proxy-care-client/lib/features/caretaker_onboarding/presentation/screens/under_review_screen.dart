import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/di/platform_providers.dart';
import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/pc_theme.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_colors.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_typography.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/onboarding/domain/entities/onboarding_destination.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/load_failed.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/caretaker_onboarding_routes.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/usecases/caretaker_onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/controllers/under_review_controller.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/l10n/caretaker_failure_messages.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/l10n/caretaker_call_time_labels.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/widgets/vkyc_time_picker_sheet.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/bank_check_failure.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/bank_check_status.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/video_kyc_status.dart';

/// C6 Under review (Caretaker app): the status timeline (details
/// submitted, bank account, video KYC call, approval), Reschedule call,
/// Update bank details after a failed bank check, and Go to home. A
/// rejected application shows the reason, with no reschedule and no Home.
/// Refreshes on open, on return to the app and on pull-to-refresh. Back
/// leaves the app.
class UnderReviewScreen extends ConsumerWidget {
  const UnderReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(underReviewProvider, (_, next) {
      if (next case AsyncData(:final value)) _leaveWhenMovedOn(context, value.progress);
    });
    final l10n = AppLocalizations.of(context);
    final review = ref.watch(underReviewProvider);
    final progress = review.value?.progress;
    return OnboardingScaffold(
      title: l10n.caretakerReviewTitle,
      onRefresh: ref.read(underReviewProvider.notifier).refresh,
      body: _content(l10n, ref, review),
      actions: [
        if (progress != null && !progress.isRejected)
          Semantics(
            identifier: 'underReview.goHome',
            child: PcButton(
              label: l10n.caretakerReviewGoHome,
              variant: PcButtonVariant.outlined,
              fullWidth: true,
              onPressed: () => context.go(CaretakerOnboardingRoutes.home.location()),
            ),
          ),
      ],
    );
  }

  Widget _content(AppLocalizations l10n, WidgetRef ref, AsyncValue<UnderReviewState> review) {
    if (review.hasValue) return _Review(state: review.requireValue);
    if (!review.isLoading && review.hasError) {
      return LoadFailed(
        message: l10n.caretakerReviewLoadError,
        retryLabel: l10n.caretakerRetry,
        onRetry: () => ref.invalidate(underReviewProvider),
      );
    }
    return const Center(child: CircularProgressIndicator());
  }

  /// An approved caretaker goes to Home; one whose application is not
  /// submitted goes to the checklist.
  static void _leaveWhenMovedOn(BuildContext context, OnboardingProgress progress) {
    final location = switch (CaretakerOnboardingProgress.toOnboardingDestination(progress)) {
      OnboardingDestination.caretakerHome => CaretakerOnboardingRoutes.home.location(),
      OnboardingDestination.kycChecklist => CaretakerOnboardingRoutes.checklist.location(),
      _ => null,
    };
    if (location != null) context.go(location);
  }
}

class _Review extends ConsumerWidget {
  const _Review({required this.state});

  final UnderReviewState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.pc.colors;
    final progress = state.progress;
    final rejectedReason = progress.rejectedReason;
    final failure = state.rescheduleFailure;
    final failureMessage = failure == null ? null : l10n.caretakerSaveFailure(failure);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            progress.isRejected ? l10n.caretakerReviewRejectedHeading : l10n.caretakerReviewHeading,
            style: PcTypeScale.h2.copyWith(color: colors.text),
          ),
        ),
        const SizedBox(height: PcSpacing.space2),
        if (progress.isRejected)
          PcBanner.note(
            message: rejectedReason == null ? l10n.caretakerReviewRejectedHeading : l10n.caretakerReviewRejectedReason(rejectedReason),
            tone: PcTone.error,
            icon: const Icon(Icons.error_outline),
          )
        else
          Text(l10n.caretakerReviewBody, style: PcTypeScale.bodyLg.copyWith(color: colors.textMuted)),
        const SizedBox(height: PcSpacing.space6),
        PcTimeline(
          entries: [
            PcTimelineEntry(
              title: l10n.caretakerReviewDetailsSubmitted,
              state: PcTimelineState.done,
              stateLabel: l10n.caretakerReviewStateDone,
            ),
            _bankEntry(context, l10n, progress),
            _callEntry(context, ref, l10n),
            _approvalEntry(l10n, progress),
          ],
        ),
        if (failureMessage != null) ...[
          const SizedBox(height: PcSpacing.space4),
          PcBanner.note(message: failureMessage, tone: PcTone.error, icon: const Icon(Icons.error_outline), live: true),
        ],
      ],
    );
  }

  static PcTimelineEntry _bankEntry(BuildContext context, AppLocalizations l10n, OnboardingProgress progress) {
    final update = progress.canUpdateBankDetails
        ? Semantics(
            identifier: 'underReview.updateBank',
            child: PcButton(
              label: l10n.caretakerReviewUpdateBank,
              variant: PcButtonVariant.text,
              onPressed: () => context.go(CaretakerOnboardingRoutes.payoutAccount.location()),
            ),
          )
        : null;
    return switch (progress.bankCheckStatus) {
      BankCheckStatus.VERIFIED => PcTimelineEntry(
        title: l10n.caretakerReviewBank,
        state: PcTimelineState.done,
        stateLabel: l10n.caretakerReviewStateDone,
        body: l10n.caretakerReviewBankConfirmed,
      ),
      BankCheckStatus.FAILED => PcTimelineEntry(
        title: l10n.caretakerReviewBank,
        state: PcTimelineState.failed,
        stateLabel: l10n.caretakerReviewStateFailed,
        body: switch (progress.bankCheckFailure) {
          BankCheckFailure.DEPOSIT_FAILED => l10n.caretakerReviewBankDepositFailed,
          BankCheckFailure.NAME_MISMATCH => l10n.caretakerReviewBankNameMismatch,
          BankCheckFailure.NAME_VERIFICATION_UNAVAILABLE || null => l10n.caretakerReviewBankUnconfirmed,
        },
        action: update,
      ),
      BankCheckStatus.PENDING || null => PcTimelineEntry(
        title: l10n.caretakerReviewBank,
        state: PcTimelineState.current,
        stateLabel: l10n.caretakerReviewStateConfirming,
        body: l10n.caretakerReviewBankConfirming,
      ),
    };
  }

  PcTimelineEntry _callEntry(BuildContext context, WidgetRef ref, AppLocalizations l10n) {
    final progress = state.progress;
    final callAt = progress.vkycCallAt;
    final time = callAt == null ? l10n.caretakerReviewCallNotBooked : l10n.callTimeLabel(callAt, now: ref.read(clockProvider)(), formatters: ref.watch(displayFormattersProvider));
    return switch (progress.videoKycStatus) {
      VideoKycStatus.APPROVED => PcTimelineEntry(
        title: l10n.caretakerReviewCall,
        state: PcTimelineState.done,
        stateLabel: l10n.caretakerReviewStateDone,
        body: time,
      ),
      VideoKycStatus.REJECTED => PcTimelineEntry(
        title: l10n.caretakerReviewCall,
        state: PcTimelineState.failed,
        stateLabel: l10n.caretakerReviewStateNotApproved,
        body: time,
      ),
      VideoKycStatus.PENDING => PcTimelineEntry(
        title: l10n.caretakerReviewCall,
        state: PcTimelineState.current,
        stateLabel: l10n.caretakerReviewStateUpcoming,
        body: time,
        action: progress.canRescheduleCall ? _RescheduleAction(state: state) : null,
      ),
    };
  }

  static PcTimelineEntry _approvalEntry(AppLocalizations l10n, OnboardingProgress progress) {
    if (progress.isRejected) {
      return PcTimelineEntry(title: l10n.caretakerReviewApproval, state: PcTimelineState.failed, stateLabel: l10n.caretakerReviewStateNotApproved);
    }
    if (progress.videoKycStatus == VideoKycStatus.APPROVED) {
      return PcTimelineEntry(
        title: l10n.caretakerReviewApproval,
        state: PcTimelineState.current,
        stateLabel: l10n.caretakerReviewStateInProgress,
        body: l10n.caretakerReviewApprovalWaitingBank,
      );
    }
    return PcTimelineEntry(
      title: l10n.caretakerReviewApproval,
      state: PcTimelineState.pending,
      stateLabel: l10n.caretakerReviewStateToDo,
      body: l10n.caretakerReviewApprovalBody,
    );
  }
}

/// "Reschedule call" with the past-time error above it. Closing the
/// picker without choosing keeps the booked time.
class _RescheduleAction extends ConsumerWidget {
  const _RescheduleAction({required this.state});

  final UnderReviewState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pc = context.pc;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (state.isCallTimeInPast)
          Semantics(
            liveRegion: true,
            child: Text(l10n.caretakerCallTimeInPast, style: pc.text.helper.copyWith(color: pc.colors.errorTone.accent)),
          ),
        Semantics(
          identifier: 'underReview.reschedule',
          child: PcButton(
            label: l10n.caretakerReviewReschedule,
            variant: PcButtonVariant.text,
            loading: state.isRescheduling,
            onPressed: state.isRescheduling ? null : () => _reschedule(context, ref),
          ),
        ),
      ],
    );
  }

  Future<void> _reschedule(BuildContext context, WidgetRef ref) async {
    final chosen = await showVkycTimePicker(context, initial: state.progress.vkycCallAt);
    if (chosen == null || !context.mounted) return;
    final moved = await ref.read(underReviewProvider.notifier).reschedule(chosen);
    if (moved && context.mounted) showPcSnackBar(context, AppLocalizations.of(context).caretakerReviewRescheduled);
  }
}
