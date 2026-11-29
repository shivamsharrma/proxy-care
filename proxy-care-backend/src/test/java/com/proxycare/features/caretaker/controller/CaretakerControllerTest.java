package com.proxycare.features.caretaker.controller;

import static com.proxycare.support.ApiErrorAssert.assertApiError;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.proxycare.support.FakeRazorpayXClient;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.ResultActions;

/**
 * GET /api/v1/caretakers/me and GET /api/v1/caretakers/me/onboarding (C1_kyc_checklist.feature). The client draws
 * the checklist from the steps and routes on the statuses: IN_PROGRESS to the checklist, SUBMITTED to Under review,
 * ACTIVE to Home.
 */
class CaretakerControllerTest extends CaretakerControllerTestBase {

    private static final String ADMIN_PHONE = "+919811111111";

    // ---- GET /me/onboarding ----

    // Scenario: New caretaker sees the MVP checklist after OTP verification
    @Test
    void newCaretakerSeesTheMvpChecklistAfterOtpVerification() throws Exception {
        testDb.insertAuthUser(caretakerId);
        mockMvc.perform(put("/api/v1/profile/me")
                        .header("Authorization", callerToken())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"role": "CARETAKER", "preferredLanguage": "EN"}
                                """))
                .andExpect(status().isOk());

        ResultActions onboardingProgress = getAsCaretaker(ONBOARDING_PATH)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("PENDING"))
                .andExpect(jsonPath("$.onboardingStatus").value("IN_PROGRESS"))
                .andExpect(jsonPath("$.videoVerificationStatus").value("PENDING"))
                .andExpect(jsonPath("$.bankVerificationStatus").value(nullValue()))
                .andExpect(jsonPath("$.bankFailureReason").value(nullValue()))
                .andExpect(jsonPath("$.stepNumber").value(2))
                .andExpect(jsonPath("$.totalSteps").value(4))
                .andExpect(jsonPath("$.rejectedReason").value(nullValue()))
                .andExpect(jsonPath("$.vkycSlotAt").value(nullValue()));
        assertStepStates(onboardingProgress, "DONE", "CURRENT", "TODO", "TODO");
    }

    // Scenario Outline: Checklist reflects saved progress when resuming | basic info completed | Step 3 of 4
    @Test
    void resumingWithBasicInfoCompletedIsStepThreeOfFour() throws Exception {
        insertOnboardingCaretakerAt(3);

        ResultActions onboardingProgress = getAsCaretaker(ONBOARDING_PATH)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.onboardingStatus").value("IN_PROGRESS"))
                .andExpect(jsonPath("$.stepNumber").value(3))
                .andExpect(jsonPath("$.totalSteps").value(4));
        assertStepStates(onboardingProgress, "DONE", "DONE", "CURRENT", "TODO");
    }

    // Scenario Outline: Checklist reflects saved progress when resuming | photo taken and call booked | Step 4 of 4
    @Test
    void resumingWithPhotoTakenAndCallBookedIsStepFourOfFour() throws Exception {
        insertOnboardingCaretakerAt(4);

        ResultActions onboardingProgress = getAsCaretaker(ONBOARDING_PATH)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.stepNumber").value(4));
        assertStepStates(onboardingProgress, "DONE", "DONE", "DONE", "CURRENT");
    }

    // Scenario: Submitted caretaker is not shown the checklist (the client routes SUBMITTED to Under review).
    // Once SUBMITTED, every step is Done at step 4 of 4, whatever kyc_step holds.
    @Test
    void submittedCaretakerSeesEveryStepDoneWhateverTheStoredStep() throws Exception {
        insertCaretakerProfile(caretakerId, PHONE);
        testDb.insertCaretaker(caretakerId, "PENDING", "SUBMITTED", "PENDING", "PENDING", 3);

        ResultActions onboardingProgress = getAsCaretaker(ONBOARDING_PATH)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.onboardingStatus").value("SUBMITTED"))
                .andExpect(jsonPath("$.bankVerificationStatus").value("PENDING"))
                .andExpect(jsonPath("$.stepNumber").value(4))
                .andExpect(jsonPath("$.totalSteps").value(4));
        assertStepStates(onboardingProgress, "DONE", "DONE", "DONE", "DONE");
    }

    // Scenario: Active caretaker goes straight to Home (the client routes ACTIVE to Home)
    @Test
    void activeCaretakerIsReturnedAsActiveWithOnboardingCompleted() throws Exception {
        insertCaretakerProfile(caretakerId, PHONE);
        testDb.insertCaretaker(caretakerId, "ACTIVE", "COMPLETED", "APPROVED", "VERIFIED", 4);

        ResultActions onboardingProgress = getAsCaretaker(ONBOARDING_PATH)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("ACTIVE"))
                .andExpect(jsonPath("$.onboardingStatus").value("COMPLETED"))
                .andExpect(jsonPath("$.videoVerificationStatus").value("APPROVED"))
                .andExpect(jsonPath("$.bankVerificationStatus").value("VERIFIED"))
                .andExpect(jsonPath("$.stepNumber").value(4));
        assertStepStates(onboardingProgress, "DONE", "DONE", "DONE", "DONE");
    }

    @Test
    void failedBankVerificationShowsTheLatestAttemptsReason() throws Exception {
        insertOnboardingCaretakerAt(4);
        putAsCaretaker(PAYOUT_ACCOUNT_PATH, payoutAccountBody()).andExpect(status().isOk());
        recordLatestValidationOutcome(FakeRazorpayXClient.ACCOUNT_STATUS_ACTIVE, "Someone Else", 10.0);

        getAsCaretaker(ONBOARDING_PATH)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.bankVerificationStatus").value("FAILED"))
                .andExpect(jsonPath("$.bankFailureReason").value("NAME_MISMATCH"));
    }

    // C6 Scenario: Application rejected — "I should see the rejection reason".
    @Test
    void aRejectedCaretakerSeesTheRejectionReason() throws Exception {
        UUID adminId = UUID.randomUUID();
        testDb.insertProfile(adminId, ADMIN_PHONE, "ADMIN");
        insertCaretakerProfile(caretakerId, PHONE);
        UUID caretakerRowId = testDb.insertCaretaker(caretakerId, "PENDING", "SUBMITTED", "PENDING", "VERIFIED", 4);
        mockMvc.perform(post("/api/v1/admin/caretakers/{caretakerId}/kyc-decision", caretakerRowId)
                        .header("Authorization", "Bearer " + testTokens.forUser(adminId, ADMIN_PHONE))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"decision": "REJECTED", "reason": "Face not visible on the call"}
                                """))
                .andExpect(status().isOk());

        getAsCaretaker(ONBOARDING_PATH)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.videoVerificationStatus").value("REJECTED"))
                .andExpect(jsonPath("$.rejectedReason").value("Face not visible on the call"));
    }

    @Test
    void pendingBankVerificationHasNoFailureReason() throws Exception {
        insertOnboardingCaretakerAt(4);
        putAsCaretaker(PAYOUT_ACCOUNT_PATH, payoutAccountBody()).andExpect(status().isOk());

        getAsCaretaker(ONBOARDING_PATH)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.bankVerificationStatus").value("PENDING"))
                .andExpect(jsonPath("$.bankFailureReason").value(nullValue()));
    }

    @Test
    void userWhoIsAlsoACaretakerSeesTheirProgress() throws Exception {
        testDb.insertProfile(caretakerId, PHONE, "USER", "CARETAKER");
        testDb.insertOnboardingCaretaker(caretakerId, 3);

        getAsCaretaker(ONBOARDING_PATH)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.stepNumber").value(3));
    }

    // ---- GET /me ----

    @Test
    void caretakerWithNothingSavedHasNoBasicInformation() throws Exception {
        insertOnboardingCaretakerAt(2);

        getAsCaretaker(CARETAKER_PATH)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id").value(caretakerRow().id().toString()))
                .andExpect(jsonPath("$.fullName").value(nullValue()))
                .andExpect(jsonPath("$.email").value(nullValue()))
                .andExpect(jsonPath("$.status").value("PENDING"))
                .andExpect(jsonPath("$.onboardingStatus").value("IN_PROGRESS"))
                .andExpect(jsonPath("$.kycStep").value(2));
    }

    @Test
    void caretakerCreatedAtSignInHasTheSignedInPhoneAsContactNumber() throws Exception {
        testDb.insertAuthUser(caretakerId);
        mockMvc.perform(put("/api/v1/profile/me")
                        .header("Authorization", callerToken())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"role": "CARETAKER", "preferredLanguage": "EN"}
                                """))
                .andExpect(status().isOk());

        getAsCaretaker(CARETAKER_PATH)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.contactNumber").value(PHONE));
    }

    @Test
    void savedBasicInformationIsReturned() throws Exception {
        insertOnboardingCaretakerAt(2);
        putAsCaretaker(BASIC_INFORMATION_PATH, basicInformationBody("anita@example.com")).andExpect(status().isOk());

        getAsCaretaker(CARETAKER_PATH)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.fullName").value("Anita Sharma"))
                .andExpect(jsonPath("$.sex").value("FEMALE"))
                .andExpect(jsonPath("$.age").value(30))
                .andExpect(jsonPath("$.email").value("anita@example.com"))
                .andExpect(jsonPath("$.residentialAddress").value("12 MG Road, Pune"))
                .andExpect(jsonPath("$.occupation").value("Nurse"))
                .andExpect(jsonPath("$.maritalStatus").value("SINGLE"))
                .andExpect(jsonPath("$.kycStep").value(3));
    }

    // ---- Access control ----

    // A profile that held the CARETAKER role before caretakers rows existed has none until its next PUT /profile/me.
    @Test
    void caretakerWithoutACaretakerRowIsCaretakerNotFound() throws Exception {
        insertCaretakerProfile(caretakerId, PHONE);

        assertApiError(getAsCaretaker(ONBOARDING_PATH), 404, "CARETAKER_NOT_FOUND");
        assertApiError(getAsCaretaker(CARETAKER_PATH), 404, "CARETAKER_NOT_FOUND");
    }

    @Test
    void neverReturnsSomeoneElsesCaretaker() throws Exception {
        UUID someoneElsesId = UUID.randomUUID();
        insertCaretakerProfile(someoneElsesId, OTHER_PHONE);
        testDb.insertCaretaker(someoneElsesId, "ACTIVE", "COMPLETED", "APPROVED", "VERIFIED", 4);
        insertCaretakerProfile(caretakerId, PHONE);

        assertApiError(getAsCaretaker(ONBOARDING_PATH), 404, "CARETAKER_NOT_FOUND");
        assertApiError(getAsCaretaker(CARETAKER_PATH), 404, "CARETAKER_NOT_FOUND");
    }

    @Test
    void neverTakesTheCaretakerFromTheQuery() throws Exception {
        UUID someoneElsesId = UUID.randomUUID();
        insertCaretakerProfile(someoneElsesId, OTHER_PHONE);
        testDb.insertCaretaker(someoneElsesId, "ACTIVE", "COMPLETED", "APPROVED", "VERIFIED", 4);
        insertOnboardingCaretakerAt(2);

        mockMvc.perform(get(ONBOARDING_PATH)
                        .param("profileId", someoneElsesId.toString())
                        .param("caretakerId", someoneElsesId.toString())
                        .header("Authorization", callerToken()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.onboardingStatus").value("IN_PROGRESS"))
                .andExpect(jsonPath("$.stepNumber").value(2));
    }

    // A caretakers row is seeded so a 403 here cannot be the 404 of a missing row.
    @Test
    void userOnlyAccountIsAccessDenied() throws Exception {
        testDb.insertProfile(caretakerId, PHONE, "USER");
        testDb.insertOnboardingCaretaker(caretakerId, 2);

        assertApiError(getAsCaretaker(ONBOARDING_PATH), 403, "ACCESS_DENIED");
        assertApiError(getAsCaretaker(CARETAKER_PATH), 403, "ACCESS_DENIED");
    }

    // Signed in but no profiles row yet (no role chosen), so the caller has no CARETAKER role.
    @Test
    void getWithoutAProfileIsAccessDenied() throws Exception {
        testDb.insertAuthUser(caretakerId);

        assertApiError(getAsCaretaker(ONBOARDING_PATH), 403, "ACCESS_DENIED");
    }

    @Test
    void getNeedsAToken() throws Exception {
        assertApiError(mockMvc.perform(get(ONBOARDING_PATH)), 401, "UNAUTHENTICATED");
        assertApiError(mockMvc.perform(get(CARETAKER_PATH)), 401, "UNAUTHENTICATED");
    }

    private static void assertStepStates(
            ResultActions onboardingProgress,
            String mobileNumberState,
            String basicInformationState,
            String photoAndVideoKycState,
            String payoutAccountState)
            throws Exception {
        onboardingProgress
                .andExpect(jsonPath("$.steps", hasSize(4)))
                .andExpect(jsonPath("$.steps[0].step").value("MOBILE_NUMBER"))
                .andExpect(jsonPath("$.steps[0].state").value(mobileNumberState))
                .andExpect(jsonPath("$.steps[1].step").value("BASIC_INFORMATION"))
                .andExpect(jsonPath("$.steps[1].state").value(basicInformationState))
                .andExpect(jsonPath("$.steps[2].step").value("PHOTO_AND_VIDEO_KYC"))
                .andExpect(jsonPath("$.steps[2].state").value(photoAndVideoKycState))
                .andExpect(jsonPath("$.steps[3].step").value("PAYOUT_ACCOUNT"))
                .andExpect(jsonPath("$.steps[3].state").value(payoutAccountState));
    }
}
