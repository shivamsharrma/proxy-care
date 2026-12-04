// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_progress_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OnboardingProgressDto _$OnboardingProgressDtoFromJson(
  Map<String, dynamic> json,
) => OnboardingProgressDto(
  status: json['status'] as String,
  onboardingStatus: json['onboardingStatus'] as String,
  videoVerificationStatus: json['videoVerificationStatus'] as String?,
  bankVerificationStatus: json['bankVerificationStatus'] as String?,
  bankFailureReason: json['bankFailureReason'] as String?,
  stepNumber: (json['stepNumber'] as num?)?.toInt() ?? 1,
  totalSteps: (json['totalSteps'] as num?)?.toInt() ?? 4,
  steps: (json['steps'] as List<dynamic>?)?.map((e) => OnboardingStepDto.fromJson(e as Map<String, dynamic>)).toList() ?? const [],
  rejectedReason: json['rejectedReason'] as String?,
  vkycSlotAt: json['vkycSlotAt'] as String?,
);

OnboardingStepDto _$OnboardingStepDtoFromJson(Map<String, dynamic> json) => OnboardingStepDto(
  step: json['step'] as String,
  state: json['state'] as String,
);
