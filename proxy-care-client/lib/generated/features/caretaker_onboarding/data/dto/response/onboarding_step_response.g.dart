// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../../../../features/caretaker_onboarding/data/dto/response/onboarding_step_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OnboardingStepResponse _$OnboardingStepResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('OnboardingStepResponse', json, ($checkedConvert) {
  final val = OnboardingStepResponse(
    step: $checkedConvert('step', (v) => $enumDecode(_$KycStepEnumMap, v)),
    state: $checkedConvert(
      'state',
      (v) => $enumDecode(_$KycStepStateEnumMap, v),
    ),
  );
  return val;
});

const _$KycStepEnumMap = {
  KycStep.MOBILE_NUMBER: 'MOBILE_NUMBER',
  KycStep.BASIC_INFORMATION: 'BASIC_INFORMATION',
  KycStep.PHOTO_AND_VIDEO_KYC: 'PHOTO_AND_VIDEO_KYC',
  KycStep.PAYOUT_ACCOUNT: 'PAYOUT_ACCOUNT',
};

const _$KycStepStateEnumMap = {
  KycStepState.DONE: 'DONE',
  KycStepState.CURRENT: 'CURRENT',
  KycStepState.TODO: 'TODO',
};
