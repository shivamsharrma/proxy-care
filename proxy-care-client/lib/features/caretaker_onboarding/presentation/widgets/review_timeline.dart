import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/di/platform_providers.dart';
import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/routes/caretaker_onboarding_routes.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/bank_check_failure.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/bank_check_status.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/video_kyc_status.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/controllers/under_review_controller.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/l10n/caretaker_call_time_labels.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/widgets/reschedule_call_action.dart';

/// The four review steps in order: details submitted, bank account, video
/// KYC call and approval, each Done, current, failed or to do.
class ReviewTimeline extends ConsumerWidget {
  const ReviewTimeline({super.key, required this.underReviewState});

  final UnderReviewState underReviewState;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final onboardingProgress = underReviewState.progress;
    return PcTimeline(
      entries: [
        PcTimelineEntry(title: l10n.caretakerReviewDetailsSubmitted, state: PcTimelineState.done, stateLabel: l10n.caretakerReviewStateDone),
        _bankEntry(context, l10n, onboardingProgress),
        _callEntry(context, ref, l10n, onboardingProgress),
        _approvalEntry(l10n, onboardingProgress),
      ],
    );
  }

  static PcTimelineEntry _bankEntry(BuildContext context, AppLocalizations l10n, OnboardingProgress onboardingProgress) {
    final updateBankAction = onboardingProgress.canUpdateBankDetails
        ? Semantics(
            identifier: 'underReview.updateBank',
            child: PcButton(
              label: l10n.caretakerReviewUpdateBank,
              variant: PcButtonVariant.text,
              onPressed: () => context.go(CaretakerOnboardingRoutes.payoutAccount.location()),
            ),
          )
        : null;
    return switch (onboardingProgress.bankCheckStatus) {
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
        body: switch (onboardingProgress.bankCheckFailure) {
          BankCheckFailure.DEPOSIT_FAILED => l10n.caretakerReviewBankDepositFailed,
          BankCheckFailure.NAME_MISMATCH => l10n.caretakerReviewBankNameMismatch,
          BankCheckFailure.NAME_VERIFICATION_UNAVAILABLE || null => l10n.caretakerReviewBankUnconfirmed,
        },
        action: updateBankAction,
      ),
      BankCheckStatus.PENDING || null => PcTimelineEntry(
        title: l10n.caretakerReviewBank,
        state: PcTimelineState.current,
        stateLabel: l10n.caretakerReviewStateConfirming,
        body: l10n.caretakerReviewBankConfirming,
      ),
    };
  }

  PcTimelineEntry _callEntry(BuildContext context, WidgetRef ref, AppLocalizations l10n, OnboardingProgress onboardingProgress) {
    final bookedCallAt = onboardingProgress.vkycCallAt;
    final callTimeText = bookedCallAt == null ? l10n.caretakerReviewCallNotBooked : l10n.callTimeLabel(bookedCallAt, now: ref.read(clockProvider)(), formatters: ref.watch(displayFormattersProvider));
    return switch (onboardingProgress.videoKycStatus) {
      VideoKycStatus.APPROVED => PcTimelineEntry(
        title: l10n.caretakerReviewCall,
        state: PcTimelineState.done,
        stateLabel: l10n.caretakerReviewStateDone,
        body: callTimeText,
      ),
      VideoKycStatus.REJECTED => PcTimelineEntry(
        title: l10n.caretakerReviewCall,
        state: PcTimelineState.failed,
        stateLabel: l10n.caretakerReviewStateNotApproved,
        body: callTimeText,
      ),
      VideoKycStatus.PENDING => PcTimelineEntry(
        title: l10n.caretakerReviewCall,
        state: PcTimelineState.current,
        stateLabel: l10n.caretakerReviewStateUpcoming,
        body: callTimeText,
        action: onboardingProgress.canRescheduleCall ? RescheduleCallAction(underReviewState: underReviewState) : null,
      ),
    };
  }

  static PcTimelineEntry _approvalEntry(AppLocalizations l10n, OnboardingProgress onboardingProgress) {
    if (onboardingProgress.isRejected) {
      return PcTimelineEntry(title: l10n.caretakerReviewApproval, state: PcTimelineState.failed, stateLabel: l10n.caretakerReviewStateNotApproved);
    }
    if (onboardingProgress.videoKycStatus == VideoKycStatus.APPROVED) {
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
