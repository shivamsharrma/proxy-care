import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/bank_check_failure.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/bank_check_status.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/caretaker_status.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/kyc_application_status.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/kyc_step.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/kyc_step_state.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/video_kyc_status.dart';

/// One checklist step and where it stands.
final class KycStepProgress {
  const KycStepProgress({required this.step, required this.state});

  final KycStep step;

  /// Where it stands.
  final KycStepState state;
}

/// The caretaker's onboarding progress (`GET /caretakers/me/onboarding`).
///
/// PII: [rejectedReason] may describe the person; never log it.
final class OnboardingProgress {
  const OnboardingProgress({
    required this.status,
    required this.applicationStatus,
    required this.videoKycStatus,
    this.bankCheckStatus,
    this.bankCheckFailure,
    required this.stepNumber,
    required this.totalSteps,
    required this.steps,
    this.rejectedReason,
    this.vkycCallAt,
  });

  /// The account status.
  final CaretakerStatus status;

  /// The KYC application status.
  final KycApplicationStatus applicationStatus;

  /// The video KYC decision.
  final VideoKycStatus videoKycStatus;

  /// The bank check; null until the payout account is submitted.
  final BankCheckStatus? bankCheckStatus;

  /// Why the bank check failed; set only when it failed.
  final BankCheckFailure? bankCheckFailure;

  /// The current step, 1-based ("Step 2 of 4").
  final int stepNumber;

  /// The number of steps (4 in the MVP).
  final int totalSteps;

  /// The checklist, in order.
  final List<KycStepProgress> steps;

  /// The admin's reason when the video KYC was rejected.
  final String? rejectedReason;

  /// The booked video KYC call (a UTC instant); null until booked.
  final DateTime? vkycCallAt;

  /// Whether every step is done and the application is with the reviewers
  /// (or already decided), or the account is no longer pending.
  bool get isSubmitted => applicationStatus != KycApplicationStatus.IN_PROGRESS || status == CaretakerStatus.ACTIVE || status == CaretakerStatus.BLOCKED;

  /// Whether the application was not approved.
  bool get isRejected => videoKycStatus == VideoKycStatus.REJECTED;

  /// Whether the caretaker may correct the bank details: the check failed
  /// and the application was not rejected (OQ-3).
  bool get canUpdateBankDetails => bankCheckStatus == BankCheckStatus.FAILED && !isRejected;

  /// Whether the video KYC call can still be moved: no decision yet.
  bool get canRescheduleCall => videoKycStatus == VideoKycStatus.PENDING;

  /// Where [step] stands; a step missing from the list is locked.
  KycStepState stateOf(KycStep step) {
    for (final kycStepProgress in steps) {
      if (kycStepProgress.step == step) return kycStepProgress.state;
    }
    return KycStepState.TODO;
  }

  /// The step to do now, or null when none is current.
  KycStep? get currentStep {
    for (final kycStepProgress in steps) {
      if (kycStepProgress.state == KycStepState.CURRENT) return kycStepProgress.step;
    }
    return null;
  }

  /// Omits [rejectedReason].
  @override
  String toString() => 'OnboardingProgress($status, $applicationStatus, step $stepNumber of $totalSteps)';
}
