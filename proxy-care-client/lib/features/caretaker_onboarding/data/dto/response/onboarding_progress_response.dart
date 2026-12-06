import 'package:json_annotation/json_annotation.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/response/onboarding_step_response.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/bank_check_failure.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/bank_check_status.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/caretaker_status.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/kyc_application_status.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/video_kyc_status.dart';

part '../../../../../generated/features/caretaker_onboarding/data/dto/response/onboarding_progress_response.g.dart';

/// `GET /caretakers/me/onboarding`, also returned by the basic information, identity check and reschedule saves.
@JsonSerializable(createToJson: false, checked: true)
final class OnboardingProgressResponse {
  const OnboardingProgressResponse({
    required this.status,
    required this.onboardingStatus,
    required this.videoVerificationStatus,
    this.bankVerificationStatus,
    this.bankFailureReason,
    required this.stepNumber,
    required this.totalSteps,
    required this.steps,
    this.rejectedReason,
    this.vkycSlotAt,
  });

  factory OnboardingProgressResponse.fromJson(Map<String, dynamic> json) => _$OnboardingProgressResponseFromJson(json);

  final CaretakerStatus status;

  final KycApplicationStatus onboardingStatus;

  final VideoKycStatus videoVerificationStatus;

  /// Null until the payout account is submitted.
  final BankCheckStatus? bankVerificationStatus;

  /// Only when the bank check failed.
  final BankCheckFailure? bankFailureReason;

  /// 1-based.
  final int stepNumber;

  final int totalSteps;

  final List<OnboardingStepResponse> steps;

  final String? rejectedReason;

  /// ISO-8601 with offset.
  final String? vkycSlotAt;
}
