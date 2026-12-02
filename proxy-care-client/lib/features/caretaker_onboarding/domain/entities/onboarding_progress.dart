/// The caretaker account's status (`CaretakerStatus`).
enum CaretakerStatus {
  /// Not approved yet.
  pending,

  /// Approved: may go online.
  active,

  /// Blocked by an admin.
  blocked,

  /// A value this app version does not know.
  unknown,
}

/// How far the KYC application is (`OnboardingStatus`).
enum KycApplicationStatus {
  /// Steps still to complete.
  inProgress,

  /// Every step done; waiting for review.
  submitted,

  /// Reviewed.
  completed,

  /// A value this app version does not know.
  unknown,
}

/// The admin's video KYC decision (`VideoVerificationStatus`).
enum VideoKycStatus {
  /// Not decided yet (the call is booked or still to happen).
  pending,

  /// Approved.
  approved,

  /// Rejected: the application is not approved.
  rejected,

  /// A value this app version does not know.
  unknown,
}

/// Where the ₹1 test deposit to the payout account stands
/// (`BankVerificationStatus`).
enum BankCheckStatus {
  /// Sent; waiting for the bank.
  pending,

  /// The account is confirmed.
  verified,

  /// The check failed; the caretaker can update the bank details.
  failed,

  /// A value this app version does not know.
  unknown,
}

/// Why the bank check failed (`BankVerificationFailureReason`).
enum BankCheckFailure {
  /// ₹1 could not be sent to the account.
  depositFailed,

  /// The bank's account holder name is different.
  nameMismatch,

  /// The bank did not return a name to compare.
  nameVerificationUnavailable,

  /// A value this app version does not know.
  unknown,
}

/// A KYC checklist step (`OnboardingStep`), in order.
enum KycStep {
  /// The verified mobile number (done at sign-in).
  mobileNumber,

  /// C2 Basic information.
  basicInformation,

  /// C4 Photo & identity check.
  photoAndVideoKyc,

  /// C5 Payout account.
  payoutAccount,

  /// A value this app version does not know.
  unknown,
}

/// Where a checklist step stands (`OnboardingStepState`).
enum KycStepState {
  /// Finished; can be reopened.
  done,

  /// The step to do now.
  current,

  /// Locked until earlier steps are done.
  todo,
}

/// One checklist step and where it stands.
final class KycStepProgress {
  /// Creates the step.
  const KycStepProgress({required this.step, required this.state});

  /// The step.
  final KycStep step;

  /// Where it stands.
  final KycStepState state;
}

/// The caretaker's onboarding progress (`GET /caretakers/me/onboarding`).
///
/// PII: [rejectedReason] may describe the person; never log it.
final class OnboardingProgress {
  /// Creates the progress.
  const OnboardingProgress({
    required this.status,
    required this.applicationStatus,
    this.videoKycStatus = VideoKycStatus.pending,
    this.bankCheckStatus,
    this.bankCheckFailure,
    this.stepNumber = 1,
    this.totalSteps = 4,
    this.steps = const [],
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
  bool get isSubmitted => applicationStatus != KycApplicationStatus.inProgress || status == CaretakerStatus.active || status == CaretakerStatus.blocked;

  /// Whether the application was not approved.
  bool get isRejected => videoKycStatus == VideoKycStatus.rejected;

  /// Whether the caretaker may correct the bank details: the check failed
  /// and the application was not rejected (OQ-3).
  bool get canUpdateBankDetails => bankCheckStatus == BankCheckStatus.failed && !isRejected;

  /// Whether the video KYC call can still be moved: no decision yet.
  bool get canRescheduleCall => videoKycStatus == VideoKycStatus.pending;

  /// Where [step] stands; a step missing from the list is locked.
  KycStepState stateOf(KycStep step) {
    for (final entry in steps) {
      if (entry.step == step) return entry.state;
    }
    return KycStepState.todo;
  }

  /// The step to do now, or null when none is current.
  KycStep? get currentStep {
    for (final entry in steps) {
      if (entry.state == KycStepState.current) return entry.step;
    }
    return null;
  }

  /// Omits [rejectedReason].
  @override
  String toString() => 'OnboardingProgress($status, $applicationStatus, step $stepNumber of $totalSteps)';
}
