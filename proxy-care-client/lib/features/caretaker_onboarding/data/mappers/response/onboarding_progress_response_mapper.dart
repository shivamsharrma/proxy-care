import 'package:proxy_care_client/core/formatting/date_time_rules.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/response/onboarding_progress_response.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/mappers/response/onboarding_step_response_mapper.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/onboarding_progress.dart';

extension OnboardingProgressResponseMapper on OnboardingProgressResponse {
  OnboardingProgress toEntity() {
    final slotAt = vkycSlotAt;
    return OnboardingProgress(
      status: status,
      applicationStatus: onboardingStatus,
      videoKycStatus: videoVerificationStatus,
      bankCheckStatus: bankVerificationStatus,
      bankCheckFailure: bankFailureReason,
      stepNumber: stepNumber,
      totalSteps: totalSteps,
      steps: [for (final step in steps) step.toEntity()],
      rejectedReason: rejectedReason,
      vkycCallAt: slotAt == null ? null : ApiDateTime.parseInstant(slotAt),
    );
  }
}
