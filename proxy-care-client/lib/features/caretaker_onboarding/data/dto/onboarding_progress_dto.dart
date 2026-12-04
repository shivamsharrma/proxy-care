import 'package:json_annotation/json_annotation.dart';

part 'onboarding_progress_dto.g.dart';

/// `OnboardingProgressResponse` of `GET /caretakers/me/onboarding` and the
/// C2, C4 and reschedule saves.
@JsonSerializable(createToJson: false)
final class OnboardingProgressDto {
  /// Creates the DTO.
  const OnboardingProgressDto({
    required this.status,
    required this.onboardingStatus,
    this.videoVerificationStatus,
    this.bankVerificationStatus,
    this.bankFailureReason,
    this.stepNumber = 1,
    this.totalSteps = 4,
    this.steps = const [],
    this.rejectedReason,
    this.vkycSlotAt,
  });

  /// Decodes the response body.
  factory OnboardingProgressDto.fromJson(Map<String, dynamic> json) => _$OnboardingProgressDtoFromJson(json);

  /// `PENDING`, `ACTIVE` or `BLOCKED`.
  final String status;

  /// `IN_PROGRESS`, `SUBMITTED` or `COMPLETED`.
  final String onboardingStatus;

  /// `PENDING`, `APPROVED` or `REJECTED`.
  final String? videoVerificationStatus;

  /// `PENDING`, `VERIFIED` or `FAILED`; null until the payout account is
  /// submitted.
  final String? bankVerificationStatus;

  /// `DEPOSIT_FAILED`, `NAME_MISMATCH` or `NAME_VERIFICATION_UNAVAILABLE`;
  /// only when the bank check failed.
  final String? bankFailureReason;

  /// The current step, 1-based.
  final int stepNumber;

  /// The number of steps.
  final int totalSteps;

  /// The checklist, in order.
  final List<OnboardingStepDto> steps;

  /// The admin's rejection reason.
  final String? rejectedReason;

  /// The booked call, ISO-8601 with offset.
  final String? vkycSlotAt;
}

/// `OnboardingStepResponse`: one checklist step.
@JsonSerializable(createToJson: false)
final class OnboardingStepDto {
  /// Creates the DTO.
  const OnboardingStepDto({required this.step, required this.state});

  /// Decodes one step.
  factory OnboardingStepDto.fromJson(Map<String, dynamic> json) => _$OnboardingStepDtoFromJson(json);

  /// `MOBILE_NUMBER`, `BASIC_INFORMATION`, `PHOTO_AND_VIDEO_KYC` or
  /// `PAYOUT_ACCOUNT`.
  final String step;

  /// `DONE`, `CURRENT` or `TODO`.
  final String state;
}
