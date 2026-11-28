package com.proxycare.features.caretaker.dto.response;

import com.proxycare.features.caretaker.enums.OnboardingStep;
import com.proxycare.features.caretaker.enums.OnboardingStepState;

public record OnboardingStepResponse(OnboardingStep step, OnboardingStepState state) {}
