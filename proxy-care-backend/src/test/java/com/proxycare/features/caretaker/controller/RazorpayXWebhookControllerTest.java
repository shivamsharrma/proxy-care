package com.proxycare.features.caretaker.controller;

import static com.proxycare.support.ApiErrorAssert.assertApiError;
import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.proxycare.support.BankVerificationRequestRow;
import com.proxycare.support.CaretakerRow;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.util.HexFormat;
import java.util.UUID;
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.ResultActions;

/**
 * POST /api/v1/webhooks/razorpayx: RazorpayX reports a test deposit's outcome. Public, so the HMAC signature over the
 * raw body is the authentication; a repeated event id changes nothing.
 */
class RazorpayXWebhookControllerTest extends CaretakerControllerTestBase {

    private static final String WEBHOOK_PATH = "/api/v1/webhooks/razorpayx";
    // application-test.yml: proxycare.razorpayx.webhook-secret
    private static final String WEBHOOK_SECRET = "test-razorpayx-webhook-secret";
    private static final String EVENT_ID = "evt_1";
    private static final String ADMIN_PHONE = "+919811111111";

    private String validationId;

    /** A submitted caretaker whose Rs 1 the job has sent, so the attempt has a validation id and is PENDING. */
    @BeforeEach
    void sendTheTestDeposit() throws Exception {
        insertOnboardingCaretakerAt(4);
        putAsCaretaker(PAYOUT_ACCOUNT_PATH, payoutAccountBody()).andExpect(status().isOk());
        bankVerificationJob.processDueAttempts();
        validationId = latestAttempt().razorpayxValidationId();
    }

    @Test
    void aCompletedDepositWithAMatchingNameVerifiesTheAccount() throws Exception {
        postSigned(EVENT_ID, validationEvent(validationId, "completed", "active", 95.0)).andExpect(status().isOk());

        assertThat(latestAttempt().status()).isEqualTo("VERIFIED");
        assertThat(latestAttempt().failureReason()).isNull();
        assertThat(caretakerRow().bankVerificationStatus()).isEqualTo("VERIFIED");
        assertThat(caretakerRow().status()).isEqualTo("PENDING");
        assertThat(testDb.count("webhook_events")).isEqualTo(1);
    }

    @Test
    void aVerifiedAccountActivatesACaretakerWhoseVideoIsApproved() throws Exception {
        approveTheVideo();

        postSigned(EVENT_ID, validationEvent(validationId, "completed", "active", 95.0)).andExpect(status().isOk());

        CaretakerRow caretakerRow = caretakerRow();
        assertThat(caretakerRow.status()).isEqualTo("ACTIVE");
        assertThat(caretakerRow.onboardingStatus()).isEqualTo("COMPLETED");
    }

    @Test
    void aLowNameMatchScoreIsANameMismatch() throws Exception {
        postSigned(EVENT_ID, validationEvent(validationId, "completed", "active", 40.0)).andExpect(status().isOk());

        assertThat(latestAttempt().status()).isEqualTo("FAILED");
        assertThat(latestAttempt().failureReason()).isEqualTo("NAME_MISMATCH");
        assertThat(caretakerRow().bankVerificationStatus()).isEqualTo("FAILED");
    }

    @Test
    void aFailedDepositIsDepositFailed() throws Exception {
        postSigned(EVENT_ID, validationEvent(validationId, "failed", null, null)).andExpect(status().isOk());

        assertThat(latestAttempt().status()).isEqualTo("FAILED");
        assertThat(latestAttempt().failureReason()).isEqualTo("DEPOSIT_FAILED");
    }

    @Test
    void aDepositStillRunningChangesNothingButIsRecorded() throws Exception {
        postSigned(EVENT_ID, validationEvent(validationId, "created", null, null)).andExpect(status().isOk());

        assertThat(latestAttempt().status()).isEqualTo("PENDING");
        assertThat(testDb.count("webhook_events")).isEqualTo(1);
    }

    @Test
    void aRepeatedEventIdChangesNothing() throws Exception {
        postSigned(EVENT_ID, validationEvent(validationId, "created", null, null)).andExpect(status().isOk());

        postSigned(EVENT_ID, validationEvent(validationId, "completed", "active", 95.0)).andExpect(status().isOk());

        assertThat(latestAttempt().status()).isEqualTo("PENDING");
        assertThat(testDb.count("webhook_events")).isEqualTo(1);
    }

    @Test
    void aLateOutcomeNeverChangesADecidedAttempt() throws Exception {
        postSigned(EVENT_ID, validationEvent(validationId, "failed", null, null)).andExpect(status().isOk());

        postSigned("evt_2", validationEvent(validationId, "completed", "active", 95.0)).andExpect(status().isOk());

        assertThat(latestAttempt().status()).isEqualTo("FAILED");
        assertThat(caretakerRow().bankVerificationStatus()).isEqualTo("FAILED");
        assertThat(testDb.count("webhook_events")).isEqualTo(2);
    }

    @Test
    void aValidationNoAttemptHasIsIgnored() throws Exception {
        postSigned(EVENT_ID, validationEvent("fav_unknown", "completed", "active", 95.0)).andExpect(status().isOk());

        assertThat(latestAttempt().status()).isEqualTo("PENDING");
        assertThat(testDb.count("webhook_events")).isEqualTo(1);
    }

    @Test
    void anEventThatIsNotAboutATestDepositIsIgnored() throws Exception {
        postSigned(EVENT_ID, """
                {"event": "payout.processed", "payload": {"payout": {"entity": {"id": "pout_1"}}}}
                """).andExpect(status().isOk());

        assertThat(latestAttempt().status()).isEqualTo("PENDING");
    }

    @Test
    void aWrongSignatureIsRejectedAndNothingIsStored() throws Exception {
        String body = validationEvent(validationId, "completed", "active", 95.0);

        assertApiError(postWebhook(EVENT_ID, body, sign("{}")), 400, "WEBHOOK_SIGNATURE_INVALID");

        assertThat(latestAttempt().status()).isEqualTo("PENDING");
        assertThat(testDb.count("webhook_events")).isZero();
    }

    @Test
    void theSignatureCoversTheExactBytes() throws Exception {
        String body = validationEvent(validationId, "completed", "active", 95.0);

        assertApiError(postWebhook(EVENT_ID, body + " ", sign(body)), 400, "WEBHOOK_SIGNATURE_INVALID");
    }

    @Test
    void anUpperCaseSignatureIsAccepted() throws Exception {
        String body = validationEvent(validationId, "completed", "active", 95.0);

        postWebhook(EVENT_ID, body, sign(body).toUpperCase()).andExpect(status().isOk());

        assertThat(latestAttempt().status()).isEqualTo("VERIFIED");
    }

    @Test
    void aMissingSignatureIsRejected() throws Exception {
        assertApiError(mockMvc.perform(post(WEBHOOK_PATH)
                        .header("X-Razorpay-Event-Id", EVENT_ID)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(validationEvent(validationId, "completed", "active", 95.0))),
                400, "WEBHOOK_SIGNATURE_INVALID");

        assertThat(testDb.count("webhook_events")).isZero();
    }

    // The body can't be read, so RazorpayX must retry: a non-2xx, and no event id is recorded.
    @Test
    void aSignedBodyThatIsNotJsonIsABadGateway() throws Exception {
        assertApiError(postSigned(EVENT_ID, "not json"), 502, "EXTERNAL_SERVICE_ERROR");

        assertThat(testDb.count("webhook_events")).isZero();
    }

    private void approveTheVideo() throws Exception {
        UUID adminId = UUID.randomUUID();
        testDb.insertProfile(adminId, ADMIN_PHONE, "ADMIN");
        mockMvc.perform(post("/api/v1/admin/caretakers/{caretakerId}/kyc-decision", caretakerRow().id())
                        .header("Authorization", "Bearer " + testTokens.forUser(adminId, ADMIN_PHONE))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"decision": "APPROVED"}
                                """))
                .andExpect(status().isOk());
    }

    private BankVerificationRequestRow latestAttempt() {
        return testDb.bankVerificationRequestsOf(caretakerRow().id()).getLast();
    }

    private ResultActions postSigned(String eventId, String body) throws Exception {
        return postWebhook(eventId, body, sign(body));
    }

    private ResultActions postWebhook(String eventId, String body, String signature) throws Exception {
        return mockMvc.perform(post(WEBHOOK_PATH)
                .header("X-Razorpay-Event-Id", eventId)
                .header("X-Razorpay-Signature", signature)
                .contentType(MediaType.APPLICATION_JSON)
                .content(body.getBytes(StandardCharsets.UTF_8)));
    }

    private static String validationEvent(
            String validationId, String status, String accountStatus, Double nameMatchScore) {
        String results = accountStatus == null
                ? "null"
                : """
                        {"account_status": "%s", "registered_name": "Anita Sharma", "name_match_score": %s}
                        """.formatted(accountStatus, nameMatchScore);
        return """
                {"event": "fund_account.validation.%s",
                 "payload": {"fund_account.validation": {"entity": {
                     "id": "%s", "status": "%s", "results": %s,
                     "fund_account": {"id": "fa_1", "contact_id": "cont_1"}, "notes": []}}}}
                """.formatted(status, validationId, status, results);
    }

    private static String sign(String body) throws GeneralSecurityException {
        Mac mac = Mac.getInstance("HmacSHA256");
        mac.init(new SecretKeySpec(WEBHOOK_SECRET.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
        return HexFormat.of().formatHex(mac.doFinal(body.getBytes(StandardCharsets.UTF_8)));
    }
}
