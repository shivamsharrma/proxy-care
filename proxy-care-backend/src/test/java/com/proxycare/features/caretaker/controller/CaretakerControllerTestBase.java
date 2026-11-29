package com.proxycare.features.caretaker.controller;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;

import com.jayway.jsonpath.JsonPath;
import com.proxycare.features.caretaker.scheduler.BankVerificationJob;
import com.proxycare.support.CaretakerRow;
import com.proxycare.support.FakeIfscDirectory;
import com.proxycare.support.IntegrationTest;
import java.time.Duration;
import java.time.ZonedDateTime;
import java.util.UUID;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.ResultActions;

/**
 * Shared set-up for the caretaker endpoint tests: the caller is a CARETAKER profile with {@link #PHONE}, and the
 * request bodies are valid unless a test changes them. No context configuration, so the shared context is kept.
 */
public abstract class CaretakerControllerTestBase extends IntegrationTest {

    protected static final String PHONE = "+919988776655";
    protected static final String OTHER_PHONE = "+919800000000";
    protected static final String CARETAKER_PATH = "/api/v1/caretakers/me";
    protected static final String ONBOARDING_PATH = "/api/v1/caretakers/me/onboarding";
    protected static final String BASIC_INFORMATION_PATH = "/api/v1/caretakers/me/basic-information";
    protected static final String IDENTITY_CHECK_PATH = "/api/v1/caretakers/me/identity-check";
    protected static final String VKYC_BOOKING_PATH = "/api/v1/caretakers/me/vkyc-booking";
    protected static final String PAYOUT_ACCOUNT_PATH = "/api/v1/caretakers/me/payout-account";
    protected static final String ACCOUNT_HOLDER_NAME = "Anita Sharma";
    protected static final String ACCOUNT_NUMBER = "50100123456789";
    protected static final String ACCOUNT_LAST4 = "6789";

    @Autowired
    protected BankVerificationJob bankVerificationJob;

    protected final UUID caretakerId = UUID.randomUUID();

    protected void insertCaretakerProfile(UUID profileId, String phone) {
        testDb.insertProfile(profileId, phone, "CARETAKER");
    }

    /** A CARETAKER caller still onboarding at {@code kycStep}. */
    protected void insertOnboardingCaretakerAt(int kycStep) {
        insertCaretakerProfile(caretakerId, PHONE);
        testDb.insertOnboardingCaretaker(caretakerId, kycStep);
    }

    /**
     * Sends the Rs 1 for the caller's latest attempt (the job's first run), lets RazorpayX complete it with these
     * results, and lets the job's next check record the outcome.
     */
    protected void recordLatestValidationOutcome(String accountStatus, String registeredName, Double nameMatchScore) {
        bankVerificationJob.processDueAttempts();
        String validationId = testDb.bankVerificationRequestsOf(caretakerRow().id()).getLast().razorpayxValidationId();
        fakeRazorpayXClient.completeValidation(validationId, accountStatus, registeredName, nameMatchScore);
        mutableClock.advance(Duration.ofMinutes(1));
        bankVerificationJob.processDueAttempts();
    }

    protected CaretakerRow caretakerRow() {
        return testDb.caretakerOf(caretakerId);
    }

    /** One day ahead of the test clock. */
    protected ZonedDateTime futureSlot() {
        return ZonedDateTime.now(mutableClock).plus(Duration.ofDays(1));
    }

    protected ResultActions getAsCaretaker(String path) throws Exception {
        return mockMvc.perform(get(path).header("Authorization", callerToken()));
    }

    protected ResultActions putAsCaretaker(String path, String body) throws Exception {
        return putAs(caretakerId, PHONE, path, body);
    }

    protected ResultActions putAs(UUID profileId, String phone, String path, String body) throws Exception {
        return mockMvc.perform(put(path)
                .header("Authorization", "Bearer " + testTokens.forUser(profileId, phone))
                .contentType(MediaType.APPLICATION_JSON)
                .content(body));
    }

    protected ResultActions putWithoutToken(String path, String body) throws Exception {
        return mockMvc.perform(put(path).contentType(MediaType.APPLICATION_JSON).content(body));
    }

    protected String callerToken() {
        return "Bearer " + testTokens.forUser(caretakerId, PHONE);
    }

    protected static String basicInformationBody(String email) {
        return """
                {"fullName": " Anita Sharma ", "sex": "FEMALE", "age": 30, "email": "%s",
                 "residentialAddress": " 12 MG Road, Pune ", "occupation": "Nurse", "maritalStatus": "SINGLE"}
                """.formatted(email);
    }

    protected static String identityCheckBody(String storagePath, ZonedDateTime vkycSlotAt) {
        return """
                {"photo": {"storagePath": "%s", "fileName": "photo.jpg", "mimeType": "image/jpeg", "sizeBytes": 2048},
                 "vkycSlotAt": "%s"}
                """.formatted(storagePath, vkycSlotAt);
    }

    protected static String vkycBookingBody(ZonedDateTime vkycSlotAt) {
        return """
                {"vkycSlotAt": "%s"}
                """.formatted(vkycSlotAt);
    }

    protected static String payoutAccountBody(String accountNumber, String ifsc) {
        return """
                {"accountHolderName": " %s ", "accountNumber": "%s", "ifsc": "%s"}
                """.formatted(ACCOUNT_HOLDER_NAME, accountNumber, ifsc);
    }

    protected static String payoutAccountBody() {
        return payoutAccountBody(ACCOUNT_NUMBER, FakeIfscDirectory.KNOWN_IFSC);
    }

    protected static ZonedDateTime readZonedDateTime(ResultActions resultActions, String jsonPath) throws Exception {
        String responseBody = resultActions.andReturn().getResponse().getContentAsString();
        return ZonedDateTime.parse(JsonPath.read(responseBody, jsonPath));
    }
}
