// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../../../../features/caretaker_onboarding/data/dto/response/onboarding_progress_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OnboardingProgressResponse _$OnboardingProgressResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('OnboardingProgressResponse', json, ($checkedConvert) {
  final val = OnboardingProgressResponse(
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$CaretakerStatusEnumMap, v),
    ),
    onboardingStatus: $checkedConvert(
      'onboardingStatus',
      (v) => $enumDecode(_$KycApplicationStatusEnumMap, v),
    ),
    videoVerificationStatus: $checkedConvert(
      'videoVerificationStatus',
      (v) => $enumDecode(_$VideoKycStatusEnumMap, v),
    ),
    bankVerificationStatus: $checkedConvert(
      'bankVerificationStatus',
      (v) => $enumDecodeNullable(_$BankCheckStatusEnumMap, v),
    ),
    bankFailureReason: $checkedConvert(
      'bankFailureReason',
      (v) => $enumDecodeNullable(_$BankCheckFailureEnumMap, v),
    ),
    stepNumber: $checkedConvert('stepNumber', (v) => (v as num).toInt()),
    totalSteps: $checkedConvert('totalSteps', (v) => (v as num).toInt()),
    steps: $checkedConvert(
      'steps',
      (v) => (v as List<dynamic>)
          .map(
            (e) => OnboardingStepResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    rejectedReason: $checkedConvert('rejectedReason', (v) => v as String?),
    vkycSlotAt: $checkedConvert('vkycSlotAt', (v) => v as String?),
  );
  return val;
});

const _$CaretakerStatusEnumMap = {
  CaretakerStatus.PENDING: 'PENDING',
  CaretakerStatus.ACTIVE: 'ACTIVE',
  CaretakerStatus.BLOCKED: 'BLOCKED',
};

const _$KycApplicationStatusEnumMap = {
  KycApplicationStatus.IN_PROGRESS: 'IN_PROGRESS',
  KycApplicationStatus.SUBMITTED: 'SUBMITTED',
  KycApplicationStatus.COMPLETED: 'COMPLETED',
};

const _$VideoKycStatusEnumMap = {
  VideoKycStatus.PENDING: 'PENDING',
  VideoKycStatus.APPROVED: 'APPROVED',
  VideoKycStatus.REJECTED: 'REJECTED',
};

const _$BankCheckStatusEnumMap = {
  BankCheckStatus.PENDING: 'PENDING',
  BankCheckStatus.VERIFIED: 'VERIFIED',
  BankCheckStatus.FAILED: 'FAILED',
};

const _$BankCheckFailureEnumMap = {
  BankCheckFailure.DEPOSIT_FAILED: 'DEPOSIT_FAILED',
  BankCheckFailure.NAME_MISMATCH: 'NAME_MISMATCH',
  BankCheckFailure.NAME_VERIFICATION_UNAVAILABLE: 'NAME_VERIFICATION_UNAVAILABLE',
};
