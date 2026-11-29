package com.proxycare.features.caretaker.mapper;

import com.proxycare.features.caretaker.dto.response.CaretakerResponse;
import com.proxycare.features.caretaker.dto.response.OnboardingProgressResponse;
import com.proxycare.features.caretaker.dto.response.OnboardingStepResponse;
import com.proxycare.features.caretaker.dto.response.PayoutAccountResponse;
import com.proxycare.features.caretaker.entity.BankVerificationRequestEntity;
import com.proxycare.features.caretaker.entity.CaretakerEntity;
import com.proxycare.features.caretaker.enums.BankVerificationFailureReason;
import java.util.List;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper
public interface CaretakerMapper {

    OnboardingProgressResponse toOnboardingProgressResponse(
            CaretakerEntity caretakerEntity,
            int stepNumber,
            int totalSteps,
            List<OnboardingStepResponse> steps,
            BankVerificationFailureReason bankFailureReason);

    CaretakerResponse toCaretakerResponse(CaretakerEntity caretakerEntity);

    @Mapping(target = "branch", source = "bankBranch")
    PayoutAccountResponse toPayoutAccountResponse(BankVerificationRequestEntity bankVerificationRequestEntity);
}
