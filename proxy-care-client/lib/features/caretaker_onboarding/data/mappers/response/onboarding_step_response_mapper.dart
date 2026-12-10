import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/response/onboarding_step_response.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/onboarding_progress.dart';

extension OnboardingStepResponseMapper on OnboardingStepResponse {
  KycStepProgress toEntity() => KycStepProgress(step: step, state: state);
}
