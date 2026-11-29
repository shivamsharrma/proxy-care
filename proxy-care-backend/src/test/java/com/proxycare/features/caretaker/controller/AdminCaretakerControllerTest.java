package com.proxycare.features.caretaker.controller;

import static com.proxycare.support.ApiErrorAssert.assertApiError;
import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.proxycare.support.CaretakerRow;
import com.proxycare.support.IntegrationTest;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.ResultActions;

/**
 * POST /api/v1/admin/caretakers/{caretakerId}/kyc-decision: an admin's video KYC decision on a submitted caretaker.
 * The caretaker becomes ACTIVE with onboarding COMPLETED once the video is approved and the bank account verified.
 */
class AdminCaretakerControllerTest extends IntegrationTest {

    private static final String ADMIN_PHONE = "+919811111111";
    private static final String CARETAKER_PHONE = "+919988776655";
    private static final String USER_PHONE = "+919822222222";
    private static final String KYC_DECISION_PATH = "/api/v1/admin/caretakers/{caretakerId}/kyc-decision";

    private final UUID adminId = UUID.randomUUID();
    private final UUID caretakerProfileId = UUID.randomUUID();

    @BeforeEach
    void insertAdminAndCaretakerProfiles() {
        testDb.insertProfile(adminId, ADMIN_PHONE, "ADMIN");
        testDb.insertProfile(caretakerProfileId, CARETAKER_PHONE, "CARETAKER");
    }

    @Test
    void approvingWhileTheBankCheckIsPendingApprovesOnlyTheVideo() throws Exception {
        UUID caretakerId = insertSubmittedCaretaker("PENDING");

        decideKyc(caretakerId, """
                        {"decision": "APPROVED"}
                        """)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id").value(caretakerId.toString()))
                .andExpect(jsonPath("$.videoVerificationStatus").value("APPROVED"))
                .andExpect(jsonPath("$.status").value("PENDING"))
                .andExpect(jsonPath("$.onboardingStatus").value("SUBMITTED"));

        CaretakerRow caretakerRow = testDb.caretakerOf(caretakerProfileId);
        assertThat(caretakerRow.videoVerificationStatus()).isEqualTo("APPROVED");
        assertThat(caretakerRow.rejectedReason()).isNull();
    }

    @Test
    void approvingAfterTheBankIsVerifiedActivatesTheCaretaker() throws Exception {
        UUID caretakerId = insertSubmittedCaretaker("VERIFIED");

        decideKyc(caretakerId, """
                        {"decision": "APPROVED"}
                        """)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("ACTIVE"))
                .andExpect(jsonPath("$.onboardingStatus").value("COMPLETED"));

        CaretakerRow caretakerRow = testDb.caretakerOf(caretakerProfileId);
        assertThat(caretakerRow.status()).isEqualTo("ACTIVE");
        assertThat(caretakerRow.onboardingStatus()).isEqualTo("COMPLETED");
    }

    @Test
    void rejectingKeepsTheTrimmedReason() throws Exception {
        UUID caretakerId = insertSubmittedCaretaker("VERIFIED");

        decideKyc(caretakerId, """
                        {"decision": "REJECTED", "reason": "  Face not visible on the call  "}
                        """)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.videoVerificationStatus").value("REJECTED"))
                .andExpect(jsonPath("$.status").value("PENDING"))
                .andExpect(jsonPath("$.onboardingStatus").value("SUBMITTED"));

        assertThat(testDb.caretakerOf(caretakerProfileId).rejectedReason()).isEqualTo("Face not visible on the call");
    }

    @Test
    void approvingIgnoresAReason() throws Exception {
        UUID caretakerId = insertSubmittedCaretaker("PENDING");

        decideKyc(caretakerId, """
                        {"decision": "APPROVED", "reason": "Looks fine"}
                        """)
                .andExpect(status().isOk());

        assertThat(testDb.caretakerOf(caretakerProfileId).rejectedReason()).isNull();
    }

    @Test
    void rejectingWithoutAReasonIsRejected() throws Exception {
        UUID caretakerId = insertSubmittedCaretaker("PENDING");

        assertApiError(decideKyc(caretakerId, """
                        {"decision": "REJECTED"}
                        """), 400, "VALIDATION_FAILED")
                .andExpect(jsonPath("$.fieldErrors.reason").value("must not be blank when rejecting"));

        assertThat(testDb.caretakerOf(caretakerProfileId).videoVerificationStatus()).isEqualTo("PENDING");
    }

    @Test
    void aBlankReasonCountsAsNone() throws Exception {
        UUID caretakerId = insertSubmittedCaretaker("PENDING");

        assertApiError(decideKyc(caretakerId, """
                        {"decision": "REJECTED", "reason": "   "}
                        """), 400, "VALIDATION_FAILED")
                .andExpect(jsonPath("$.fieldErrors.reason").exists());
    }

    @Test
    void aReasonOverFiveHundredCharactersIsRejected() throws Exception {
        UUID caretakerId = insertSubmittedCaretaker("PENDING");

        assertApiError(decideKyc(caretakerId, """
                        {"decision": "REJECTED", "reason": "%s"}
                        """.formatted("x".repeat(501))), 400, "VALIDATION_FAILED")
                .andExpect(jsonPath("$.fieldErrors.reason").exists());
    }

    @Test
    void aMissingDecisionIsRejected() throws Exception {
        UUID caretakerId = insertSubmittedCaretaker("PENDING");

        assertApiError(decideKyc(caretakerId, "{}"), 400, "VALIDATION_FAILED")
                .andExpect(jsonPath("$.fieldErrors.decision").exists());
    }

    @Test
    void aCaretakerStillOnboardingIsKycNotSubmitted() throws Exception {
        UUID caretakerId = testDb.insertOnboardingCaretaker(caretakerProfileId, 4);

        assertApiError(decideKyc(caretakerId, """
                        {"decision": "APPROVED"}
                        """), 409, "KYC_NOT_SUBMITTED");
    }

    @Test
    void anAlreadyDecidedVideoIsKycNotSubmitted() throws Exception {
        UUID caretakerId = testDb.insertCaretaker(caretakerProfileId, "PENDING", "SUBMITTED", "REJECTED", "PENDING", 4);

        assertApiError(decideKyc(caretakerId, """
                        {"decision": "APPROVED"}
                        """), 409, "KYC_NOT_SUBMITTED");

        assertThat(testDb.caretakerOf(caretakerProfileId).videoVerificationStatus()).isEqualTo("REJECTED");
    }

    @Test
    void anUnknownCaretakerIsCaretakerNotFound() throws Exception {
        assertApiError(decideKyc(UUID.randomUUID(), """
                        {"decision": "APPROVED"}
                        """), 404, "CARETAKER_NOT_FOUND");
    }

    @Test
    void aCaretakerIsAccessDenied() throws Exception {
        UUID caretakerId = insertSubmittedCaretaker("VERIFIED");

        assertApiError(mockMvc.perform(post(KYC_DECISION_PATH, caretakerId)
                        .header("Authorization", "Bearer " + testTokens.forUser(caretakerProfileId, CARETAKER_PHONE))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"decision": "APPROVED"}
                                """)), 403, "ACCESS_DENIED");

        assertThat(testDb.caretakerOf(caretakerProfileId).videoVerificationStatus()).isEqualTo("PENDING");
    }

    @Test
    void aUserOnlyAccountIsAccessDenied() throws Exception {
        UUID caretakerId = insertSubmittedCaretaker("VERIFIED");
        UUID userId = UUID.randomUUID();
        testDb.insertProfile(userId, USER_PHONE, "USER");

        assertApiError(mockMvc.perform(post(KYC_DECISION_PATH, caretakerId)
                        .header("Authorization", "Bearer " + testTokens.forUser(userId, USER_PHONE))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"decision": "APPROVED"}
                                """)), 403, "ACCESS_DENIED");

        assertThat(testDb.caretakerOf(caretakerProfileId).videoVerificationStatus()).isEqualTo("PENDING");
    }

    @Test
    void decidingNeedsAToken() throws Exception {
        assertApiError(mockMvc.perform(post(KYC_DECISION_PATH, UUID.randomUUID())
                .contentType(MediaType.APPLICATION_JSON)
                .content("""
                        {"decision": "APPROVED"}
                        """)), 401, "UNAUTHENTICATED");
    }

    private UUID insertSubmittedCaretaker(String bankVerificationStatus) {
        return testDb.insertCaretaker(caretakerProfileId, "PENDING", "SUBMITTED", "PENDING", bankVerificationStatus, 4);
    }

    private ResultActions decideKyc(UUID caretakerId, String body) throws Exception {
        return mockMvc.perform(post(KYC_DECISION_PATH, caretakerId)
                .header("Authorization", "Bearer " + testTokens.forUser(adminId, ADMIN_PHONE))
                .contentType(MediaType.APPLICATION_JSON)
                .content(body));
    }
}
