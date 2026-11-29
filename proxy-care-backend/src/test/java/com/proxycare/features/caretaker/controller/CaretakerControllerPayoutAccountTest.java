package com.proxycare.features.caretaker.controller;

import static com.proxycare.support.ApiErrorAssert.assertApiError;
import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.not;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import com.proxycare.common.exception.ErrorCode;
import com.proxycare.support.BankVerificationRequestRow;
import com.proxycare.support.CaretakerRow;
import com.proxycare.support.FakeIfscDirectory;
import com.proxycare.support.FakeRazorpayXClient;
import java.time.Duration;
import java.time.ZonedDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
import org.hamcrest.Matchers;
import org.junit.jupiter.api.Test;
import org.springframework.test.web.servlet.MvcResult;

/**
 * PUT and GET /api/v1/caretakers/me/payout-account (C5: payout account). A submit stores a new PENDING attempt with
 * the bank and branch resolved from the IFSC on the server; the Rs 1 is sent later by BankVerificationJob.
 */
class CaretakerControllerPayoutAccountTest extends CaretakerControllerTestBase {

    // ---- PUT /me/payout-account ----

    @Test
    void firstSubmitStoresAPendingAttemptAndSubmitsTheOnboarding() throws Exception {
        insertOnboardingCaretakerAt(4);

        putAsCaretaker(PAYOUT_ACCOUNT_PATH, payoutAccountBody())
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("PENDING"))
                .andExpect(jsonPath("$.failureReason").isEmpty())
                .andExpect(jsonPath("$.accountHolderName").value(ACCOUNT_HOLDER_NAME))
                .andExpect(jsonPath("$.accountLast4").value(ACCOUNT_LAST4))
                .andExpect(jsonPath("$.ifsc").value(FakeIfscDirectory.KNOWN_IFSC))
                .andExpect(jsonPath("$.bankName").value(FakeIfscDirectory.KNOWN_BANK_NAME))
                .andExpect(jsonPath("$.branch").value(FakeIfscDirectory.KNOWN_BRANCH));

        CaretakerRow caretakerRow = caretakerRow();
        assertThat(caretakerRow.onboardingStatus()).isEqualTo("SUBMITTED");
        assertThat(caretakerRow.bankVerificationStatus()).isEqualTo("PENDING");
        assertThat(caretakerRow.status()).isEqualTo("PENDING");
    }

    @Test
    void theAttemptIsDueAtOnceAndNothingIsSentToTheBankYet() throws Exception {
        insertOnboardingCaretakerAt(4);

        putAsCaretaker(PAYOUT_ACCOUNT_PATH, payoutAccountBody()).andExpect(status().isOk());

        List<BankVerificationRequestRow> bankVerificationRequestRows = attempts();
        assertThat(bankVerificationRequestRows).hasSize(1);
        BankVerificationRequestRow bankVerificationRequestRow = bankVerificationRequestRows.getFirst();
        assertThat(bankVerificationRequestRow.status()).isEqualTo("PENDING");
        assertThat(bankVerificationRequestRow.nextCheckAt()).isEqualTo(ZonedDateTime.now(mutableClock));
        assertThat(bankVerificationRequestRow.vendorRequestedAt()).isNull();
        assertThat(bankVerificationRequestRow.razorpayxValidationId()).isNull();
        assertThat(fakeRazorpayXClient.razorpayXValidationRequests()).isEmpty();
    }

    @Test
    void theAccountNumberIsStoredEncryptedAndNeverReturned() throws Exception {
        insertOnboardingCaretakerAt(4);

        putAsCaretaker(PAYOUT_ACCOUNT_PATH, payoutAccountBody())
                .andExpect(status().isOk())
                .andExpect(content().string(not(Matchers.containsString(ACCOUNT_NUMBER))));
        getAsCaretaker(PAYOUT_ACCOUNT_PATH)
                .andExpect(content().string(not(Matchers.containsString(ACCOUNT_NUMBER))));

        BankVerificationRequestRow bankVerificationRequestRow = attempts().getFirst();
        assertThat(bankVerificationRequestRow.accountNumberEncrypted()).isNotBlank().doesNotContain(ACCOUNT_NUMBER);
        assertThat(bankVerificationRequestRow.accountLast4()).isEqualTo(ACCOUNT_LAST4);
    }

    @Test
    void submitIsLockedBeforeTheIdentityCheck() throws Exception {
        insertOnboardingCaretakerAt(3);

        assertApiError(putAsCaretaker(PAYOUT_ACCOUNT_PATH, payoutAccountBody()), 409, "KYC_STEP_LOCKED");

        assertThat(testDb.count("bank_verification_requests")).isZero();
        assertThat(caretakerRow().onboardingStatus()).isEqualTo("IN_PROGRESS");
    }

    @Test
    void aSecondSubmitWhileTheCheckIsPendingIsLocked() throws Exception {
        insertOnboardingCaretakerAt(4);
        putAsCaretaker(PAYOUT_ACCOUNT_PATH, payoutAccountBody()).andExpect(status().isOk());

        assertApiError(putAsCaretaker(PAYOUT_ACCOUNT_PATH, payoutAccountBody()), 409, "KYC_STEP_LOCKED");

        assertThat(attempts()).hasSize(1);
    }

    // C5 Scenario: Submitting twice sends a single test deposit — two taps at the same moment.
    @Test
    void twoSubmitsAtOnceStoreOneAttempt() throws Exception {
        insertOnboardingCaretakerAt(4);
        CountDownLatch startLatch = new CountDownLatch(1);
        ExecutorService executorService = Executors.newFixedThreadPool(2);
        try {
            List<Future<MvcResult>> mvcResultFutures = new ArrayList<>();
            for (int index = 0; index < 2; index++) {
                mvcResultFutures.add(executorService.submit(() -> {
                    startLatch.await();
                    return putAsCaretaker(PAYOUT_ACCOUNT_PATH, payoutAccountBody()).andReturn();
                }));
            }
            startLatch.countDown();
            List<MvcResult> mvcResults = new ArrayList<>();
            for (Future<MvcResult> mvcResultFuture : mvcResultFutures) {
                mvcResults.add(mvcResultFuture.get(30, TimeUnit.SECONDS));
            }

            assertThat(mvcResults).extracting(mvcResult -> mvcResult.getResponse().getStatus())
                    .containsExactlyInAnyOrder(200, 409);
            MvcResult conflictMvcResult = mvcResults.stream()
                    .filter(mvcResult -> mvcResult.getResponse().getStatus() == 409)
                    .findFirst()
                    .orElseThrow();
            assertThat(JsonPath.<String>read(conflictMvcResult.getResponse().getContentAsString(), "$.code"))
                    .isIn("KYC_STEP_LOCKED", "CONCURRENT_MODIFICATION");
        } finally {
            executorService.shutdownNow();
        }

        assertThat(attempts()).hasSize(1);
        assertThat(caretakerRow().onboardingStatus()).isEqualTo("SUBMITTED");
    }

    @Test
    void neverSubmitsForSomeoneElse() throws Exception {
        UUID otherCaretakerId = UUID.randomUUID();
        insertCaretakerProfile(otherCaretakerId, OTHER_PHONE);
        testDb.insertOnboardingCaretaker(otherCaretakerId, 4);
        putAs(otherCaretakerId, OTHER_PHONE, PAYOUT_ACCOUNT_PATH, payoutAccountBody()).andExpect(status().isOk());
        UUID otherCaretakerRowId = testDb.caretakerOf(otherCaretakerId).id();
        List<BankVerificationRequestRow> otherAttemptsBefore = testDb.bankVerificationRequestsOf(otherCaretakerRowId);
        insertOnboardingCaretakerAt(4);

        putAsCaretaker(PAYOUT_ACCOUNT_PATH, payoutAccountBody("123456789012", FakeIfscDirectory.KNOWN_IFSC))
                .andExpect(status().isOk());

        assertThat(testDb.bankVerificationRequestsOf(otherCaretakerRowId)).isEqualTo(otherAttemptsBefore);
        assertThat(attempts()).singleElement()
                .extracting(BankVerificationRequestRow::accountLast4).isEqualTo("9012");
    }

    @Test
    void submitIsLockedOnceTheAccountIsVerified() throws Exception {
        insertCaretakerProfile(caretakerId, PHONE);
        testDb.insertCaretaker(caretakerId, "PENDING", "SUBMITTED", "PENDING", "VERIFIED", 4);

        assertApiError(putAsCaretaker(PAYOUT_ACCOUNT_PATH, payoutAccountBody()), 409, "KYC_STEP_LOCKED");
    }

    @Test
    void submitIsLockedOnceOnboardingIsCompleted() throws Exception {
        insertCaretakerProfile(caretakerId, PHONE);
        testDb.insertCaretaker(caretakerId, "ACTIVE", "COMPLETED", "APPROVED", "FAILED", 4);

        assertApiError(putAsCaretaker(PAYOUT_ACCOUNT_PATH, payoutAccountBody()), 409, "KYC_STEP_LOCKED");
    }

    @Test
    void afterAFailedCheckTheCaretakerCanSubmitAgain() throws Exception {
        insertOnboardingCaretakerAt(4);
        putAsCaretaker(PAYOUT_ACCOUNT_PATH, payoutAccountBody()).andExpect(status().isOk());
        recordLatestValidationOutcome(FakeRazorpayXClient.ACCOUNT_STATUS_ACTIVE, "Someone Else", 10.0);
        mutableClock.advance(Duration.ofMinutes(1));

        putAsCaretaker(PAYOUT_ACCOUNT_PATH, payoutAccountBody("123456789012", FakeIfscDirectory.KNOWN_IFSC))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("PENDING"))
                .andExpect(jsonPath("$.failureReason").isEmpty())
                .andExpect(jsonPath("$.accountLast4").value("9012"));

        List<BankVerificationRequestRow> bankVerificationRequestRows = attempts();
        assertThat(bankVerificationRequestRows).extracting(BankVerificationRequestRow::status)
                .containsExactly("FAILED", "PENDING");
        assertThat(bankVerificationRequestRows.getFirst().failureReason()).isEqualTo("NAME_MISMATCH");
        assertThat(caretakerRow().bankVerificationStatus()).isEqualTo("PENDING");
        assertThat(caretakerRow().onboardingStatus()).isEqualTo("SUBMITTED");
    }

    @Test
    void anIfscTheDirectoryDoesNotKnowIsIfscNotFound() throws Exception {
        insertOnboardingCaretakerAt(4);

        assertApiError(putAsCaretaker(PAYOUT_ACCOUNT_PATH, payoutAccountBody(ACCOUNT_NUMBER, "SBIN0009999")),
                404, "IFSC_NOT_FOUND");

        assertThat(testDb.count("bank_verification_requests")).isZero();
        assertThat(caretakerRow().onboardingStatus()).isEqualTo("IN_PROGRESS");
    }

    @Test
    void anUnreachableIfscDirectoryIsServiceUnavailableAndNothingIsStored() throws Exception {
        insertOnboardingCaretakerAt(4);
        fakeIfscDirectory.failWith(ErrorCode.EXTERNAL_SERVICE_UNAVAILABLE);

        assertApiError(putAsCaretaker(PAYOUT_ACCOUNT_PATH, payoutAccountBody()), 503, "EXTERNAL_SERVICE_UNAVAILABLE");

        assertThat(testDb.count("bank_verification_requests")).isZero();
        assertThat(caretakerRow().bankVerificationStatus()).isNull();
    }

    @Test
    void aFailingIfscDirectoryIsABadGateway() throws Exception {
        insertOnboardingCaretakerAt(4);
        fakeIfscDirectory.failWith(ErrorCode.EXTERNAL_SERVICE_ERROR);

        assertApiError(putAsCaretaker(PAYOUT_ACCOUNT_PATH, payoutAccountBody()), 502, "EXTERNAL_SERVICE_ERROR");
    }

    @Test
    void anAccountNumberOutsideNineToEighteenDigitsIsRejected() throws Exception {
        insertOnboardingCaretakerAt(4);

        assertApiError(putAsCaretaker(PAYOUT_ACCOUNT_PATH, payoutAccountBody("12345678", FakeIfscDirectory.KNOWN_IFSC)),
                        400, "VALIDATION_FAILED")
                .andExpect(jsonPath("$.fieldErrors.accountNumber").value("must be 9 to 18 digits"));
        assertApiError(putAsCaretaker(PAYOUT_ACCOUNT_PATH,
                        payoutAccountBody("1234567890123456789", FakeIfscDirectory.KNOWN_IFSC)),
                        400, "VALIDATION_FAILED")
                .andExpect(jsonPath("$.fieldErrors.accountNumber").exists());
    }

    @Test
    void aMalformedIfscIsRejected() throws Exception {
        insertOnboardingCaretakerAt(4);

        assertApiError(putAsCaretaker(PAYOUT_ACCOUNT_PATH, payoutAccountBody(ACCOUNT_NUMBER, "hdfc0001234")),
                        400, "VALIDATION_FAILED")
                .andExpect(jsonPath("$.fieldErrors.ifsc").exists());
    }

    @Test
    void missingFieldsAreEachReported() throws Exception {
        insertOnboardingCaretakerAt(4);

        assertApiError(putAsCaretaker(PAYOUT_ACCOUNT_PATH, "{}"), 400, "VALIDATION_FAILED")
                .andExpect(jsonPath("$.fieldErrors.accountHolderName").exists())
                .andExpect(jsonPath("$.fieldErrors.accountNumber").exists())
                .andExpect(jsonPath("$.fieldErrors.ifsc").exists());
    }

    @Test
    void submitForACaretakerWithoutARowIsCaretakerNotFound() throws Exception {
        insertCaretakerProfile(caretakerId, PHONE);

        assertApiError(putAsCaretaker(PAYOUT_ACCOUNT_PATH, payoutAccountBody()), 404, "CARETAKER_NOT_FOUND");
    }

    @Test
    void submitByAUserOnlyAccountIsAccessDenied() throws Exception {
        testDb.insertProfile(caretakerId, PHONE, "USER");
        testDb.insertOnboardingCaretaker(caretakerId, 4);

        assertApiError(putAsCaretaker(PAYOUT_ACCOUNT_PATH, payoutAccountBody()), 403, "ACCESS_DENIED");
    }

    @Test
    void submitNeedsAToken() throws Exception {
        assertApiError(putWithoutToken(PAYOUT_ACCOUNT_PATH, payoutAccountBody()), 401, "UNAUTHENTICATED");
    }

    // ---- GET /me/payout-account ----

    @Test
    void getReturnsTheLatestAttempt() throws Exception {
        insertOnboardingCaretakerAt(4);
        putAsCaretaker(PAYOUT_ACCOUNT_PATH, payoutAccountBody()).andExpect(status().isOk());
        recordLatestValidationOutcome(FakeRazorpayXClient.ACCOUNT_STATUS_INVALID, null, null);
        mutableClock.advance(Duration.ofMinutes(1));
        putAsCaretaker(PAYOUT_ACCOUNT_PATH, payoutAccountBody("123456789012", FakeIfscDirectory.KNOWN_IFSC))
                .andExpect(status().isOk());

        getAsCaretaker(PAYOUT_ACCOUNT_PATH)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("PENDING"))
                .andExpect(jsonPath("$.accountLast4").value("9012"));
    }

    @Test
    void getShowsWhyTheLatestAttemptFailed() throws Exception {
        insertOnboardingCaretakerAt(4);
        putAsCaretaker(PAYOUT_ACCOUNT_PATH, payoutAccountBody()).andExpect(status().isOk());
        recordLatestValidationOutcome(FakeRazorpayXClient.ACCOUNT_STATUS_INVALID, null, null);

        getAsCaretaker(PAYOUT_ACCOUNT_PATH)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("FAILED"))
                .andExpect(jsonPath("$.failureReason").value("DEPOSIT_FAILED"));
    }

    @Test
    void getBeforeTheFirstSubmitIsPayoutAccountNotFound() throws Exception {
        insertOnboardingCaretakerAt(4);

        assertApiError(getAsCaretaker(PAYOUT_ACCOUNT_PATH), 404, "PAYOUT_ACCOUNT_NOT_FOUND");
    }

    @Test
    void neverReturnsSomeoneElsesPayoutAccount() throws Exception {
        UUID otherCaretakerId = UUID.randomUUID();
        insertCaretakerProfile(otherCaretakerId, OTHER_PHONE);
        testDb.insertOnboardingCaretaker(otherCaretakerId, 4);
        putAs(otherCaretakerId, OTHER_PHONE, PAYOUT_ACCOUNT_PATH, payoutAccountBody()).andExpect(status().isOk());
        insertOnboardingCaretakerAt(4);

        assertApiError(getAsCaretaker(PAYOUT_ACCOUNT_PATH), 404, "PAYOUT_ACCOUNT_NOT_FOUND");
    }

    @Test
    void getForACaretakerWithoutARowIsCaretakerNotFound() throws Exception {
        insertCaretakerProfile(caretakerId, PHONE);

        assertApiError(getAsCaretaker(PAYOUT_ACCOUNT_PATH), 404, "CARETAKER_NOT_FOUND");
    }

    @Test
    void getByAUserOnlyAccountIsAccessDenied() throws Exception {
        testDb.insertProfile(caretakerId, PHONE, "USER");
        testDb.insertOnboardingCaretaker(caretakerId, 4);

        assertApiError(getAsCaretaker(PAYOUT_ACCOUNT_PATH), 403, "ACCESS_DENIED");
    }

    @Test
    void getNeedsAToken() throws Exception {
        assertApiError(mockMvc.perform(get(PAYOUT_ACCOUNT_PATH)), 401, "UNAUTHENTICATED");
    }

    private List<BankVerificationRequestRow> attempts() {
        return testDb.bankVerificationRequestsOf(caretakerRow().id());
    }
}
