package com.proxycare.features.caretaker.dto.response;

import com.proxycare.common.model.Sex;
import com.proxycare.features.caretaker.enums.BankVerificationStatus;
import com.proxycare.features.caretaker.enums.CaretakerStatus;
import com.proxycare.features.caretaker.enums.MaritalStatus;
import com.proxycare.features.caretaker.enums.OnboardingStatus;
import com.proxycare.features.caretaker.enums.VideoVerificationStatus;
import java.util.UUID;

/**
 * The caretaker's saved basic information and statuses; C2 fields are null until saved.
 * contactNumber is the signed-in phone in E.164 form, set when the row is created; C2 shows it read-only.
 */
public record CaretakerResponse(
        UUID id,
        String fullName,
        Sex sex,
        Integer age,
        String email,
        String contactNumber,
        String residentialAddress,
        String occupation,
        MaritalStatus maritalStatus,
        CaretakerStatus status,
        OnboardingStatus onboardingStatus,
        VideoVerificationStatus videoVerificationStatus,
        BankVerificationStatus bankVerificationStatus,
        int kycStep
) {}
