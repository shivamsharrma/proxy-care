import 'package:json_annotation/json_annotation.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/kyc_step.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/enums/kyc_step_state.dart';

part '../../../../../generated/features/caretaker_onboarding/data/dto/response/onboarding_step_response.g.dart';

@JsonSerializable(createToJson: false, checked: true)
final class OnboardingStepResponse {
  const OnboardingStepResponse({required this.step, required this.state});

  factory OnboardingStepResponse.fromJson(Map<String, dynamic> json) => _$OnboardingStepResponseFromJson(json);

  final KycStep step;

  final KycStepState state;
}
