package com.proxycare.features.caretaker.controller;

import com.proxycare.features.caretaker.dto.request.SaveBasicInformationRequest;
import com.proxycare.features.caretaker.dto.request.SaveIdentityCheckRequest;
import com.proxycare.features.caretaker.dto.request.SavePayoutAccountRequest;
import com.proxycare.features.caretaker.dto.request.VkycBookingRequest;
import com.proxycare.features.caretaker.dto.response.CaretakerResponse;
import com.proxycare.features.caretaker.dto.response.OnboardingProgressResponse;
import com.proxycare.features.caretaker.dto.response.PayoutAccountResponse;
import com.proxycare.features.caretaker.interfaces.ICaretakerPayoutService;
import com.proxycare.features.caretaker.interfaces.ICaretakerService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/caretakers")
@RequiredArgsConstructor
@PreAuthorize("hasRole('CARETAKER')")
public class CaretakerController {

    private final ICaretakerService caretakerService;
    private final ICaretakerPayoutService caretakerPayoutService;

    @GetMapping("/me")
    public CaretakerResponse me() {
        return caretakerService.getCurrentCaretaker();
    }

    @GetMapping("/me/onboarding")
    public OnboardingProgressResponse onboardingProgress() {
        return caretakerService.getCurrentOnboardingProgress();
    }

    @PutMapping("/me/basic-information")
    public OnboardingProgressResponse saveBasicInformation(
            @Valid @RequestBody SaveBasicInformationRequest saveBasicInformationRequest) {
        return caretakerService.saveCurrentBasicInformation(saveBasicInformationRequest);
    }

    @PutMapping("/me/identity-check")
    public OnboardingProgressResponse saveIdentityCheck(
            @Valid @RequestBody SaveIdentityCheckRequest saveIdentityCheckRequest) {
        return caretakerService.saveCurrentIdentityCheck(saveIdentityCheckRequest);
    }

    @PutMapping("/me/vkyc-booking")
    public OnboardingProgressResponse rebookVkycCall(@Valid @RequestBody VkycBookingRequest vkycBookingRequest) {
        return caretakerService.rebookCurrentVkycCall(vkycBookingRequest);
    }

    @PutMapping("/me/payout-account")
    public PayoutAccountResponse savePayoutAccount(
            @Valid @RequestBody SavePayoutAccountRequest savePayoutAccountRequest) {
        return caretakerPayoutService.saveCurrentPayoutAccount(savePayoutAccountRequest);
    }

    @GetMapping("/me/payout-account")
    public PayoutAccountResponse payoutAccount() {
        return caretakerPayoutService.getCurrentPayoutAccount();
    }
}
