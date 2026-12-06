import 'package:proxy_care_client/core/formatting/date_time_rules.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/onboarding_progress_dto.dart';

/// Maps the API's progress; unknown values become `unknown` (a step state
/// this app does not know is shown as locked).
extension OnboardingProgressDtoMapper on OnboardingProgressDto {
  /// The domain progress.
  OnboardingProgress toEntity() {
    final bankStatus = bankVerificationStatus;
    final bankReason = bankFailureReason;
    final callAt = vkycSlotAt;
    return OnboardingProgress(
      status: caretakerStatusOf(status),
      applicationStatus: _applicationStatusOf(onboardingStatus),
      videoKycStatus: _videoKycStatusOf(videoVerificationStatus),
      bankCheckStatus: bankStatus == null ? null : bankCheckStatusOf(bankStatus),
      bankCheckFailure: bankReason == null ? null : bankCheckFailureOf(bankReason),
      stepNumber: stepNumber,
      totalSteps: totalSteps,
      steps: [for (final step in steps) step.toEntity()],
      rejectedReason: rejectedReason,
      vkycCallAt: callAt == null ? null : ApiDateTime.parseInstant(callAt),
    );
  }
}

/// Maps one checklist step.
extension OnboardingStepDtoMapper on OnboardingStepDto {
  /// The domain step.
  KycStepProgress toEntity() => KycStepProgress(
    step: switch (step) {
      'MOBILE_NUMBER' => KycStep.mobileNumber,
      'BASIC_INFORMATION' => KycStep.basicInformation,
      'PHOTO_AND_VIDEO_KYC' => KycStep.photoAndVideoKyc,
      'PAYOUT_ACCOUNT' => KycStep.payoutAccount,
      _ => KycStep.unknown,
    },
    state: switch (state) {
      'DONE' => KycStepState.done,
      'CURRENT' => KycStepState.current,
      _ => KycStepState.todo,
    },
  );
}

/// [CaretakerStatus] for the API's value.
CaretakerStatus caretakerStatusOf(String wire) => switch (wire) {
  'PENDING' => CaretakerStatus.pending,
  'ACTIVE' => CaretakerStatus.active,
  'BLOCKED' => CaretakerStatus.blocked,
  _ => CaretakerStatus.unknown,
};

/// [BankCheckStatus] for the API's `BankVerificationStatus`.
BankCheckStatus bankCheckStatusOf(String wire) => switch (wire) {
  'PENDING' => BankCheckStatus.pending,
  'VERIFIED' => BankCheckStatus.verified,
  'FAILED' => BankCheckStatus.failed,
  _ => BankCheckStatus.unknown,
};

/// [BankCheckFailure] for the API's `BankVerificationFailureReason`.
BankCheckFailure bankCheckFailureOf(String wire) => switch (wire) {
  'DEPOSIT_FAILED' => BankCheckFailure.depositFailed,
  'NAME_MISMATCH' => BankCheckFailure.nameMismatch,
  'NAME_VERIFICATION_UNAVAILABLE' => BankCheckFailure.nameVerificationUnavailable,
  _ => BankCheckFailure.unknown,
};

KycApplicationStatus _applicationStatusOf(String wire) => switch (wire) {
  'IN_PROGRESS' => KycApplicationStatus.inProgress,
  'SUBMITTED' => KycApplicationStatus.submitted,
  'COMPLETED' => KycApplicationStatus.completed,
  _ => KycApplicationStatus.unknown,
};

VideoKycStatus _videoKycStatusOf(String? wire) => switch (wire) {
  'PENDING' || null => VideoKycStatus.pending,
  'APPROVED' => VideoKycStatus.approved,
  'REJECTED' => VideoKycStatus.rejected,
  _ => VideoKycStatus.unknown,
};
