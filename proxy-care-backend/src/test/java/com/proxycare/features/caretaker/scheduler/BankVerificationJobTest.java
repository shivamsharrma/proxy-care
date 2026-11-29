package com.proxycare.features.caretaker.scheduler;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.proxycare.common.exception.ErrorCode;
import com.proxycare.features.caretaker.controller.CaretakerControllerTestBase;
import com.proxycare.infrastructure.payout.razorpayx.dto.request.RazorpayXBankAccountRequest;
import com.proxycare.infrastructure.payout.razorpayx.dto.request.RazorpayXContactRequest;
import com.proxycare.infrastructure.payout.razorpayx.dto.request.RazorpayXFundAccountRequest;
import com.proxycare.infrastructure.payout.razorpayx.dto.request.RazorpayXValidationRequest;
import com.proxycare.support.BankVerificationRequestRow;
import com.proxycare.support.FakeRazorpayXClient;
import java.time.Duration;
import java.time.ZonedDateTime;
import java.util.Map;
import java.util.UUID;
import org.junit.jupiter.api.Test;

/**
 * BankVerificationJob, called directly (scheduling is off in tests). It sends the Rs 1 for each due PENDING attempt
 * once, then checks it 30s later and every 10 minutes after that until an outcome is recorded (defaults of
 * proxycare.bank-verification.*); the webhook usually answers first.
 */
class BankVerificationJobTest extends CaretakerControllerTestBase {

    private static final Duration FIRST_CHECK_DELAY = Duration.ofSeconds(30);
    private static final Duration POLL_INTERVAL = Duration.ofMinutes(10);
    // application-test.yml: proxycare.razorpayx.account-number
    private static final String BUSINESS_ACCOUNT_NUMBER = "0000000000000000";

    @Test
    void aNewAttemptSendsTheTestDepositTaggedWithItsId() throws Exception {
        submitPayoutAccount();
        UUID caretakerRowId = caretakerRow().id();

        bankVerificationJob.processDueAttempts();

        BankVerificationRequestRow bankVerificationRequestRow = latestAttempt();
        RazorpayXContactRequest razorpayXContactRequest = fakeRazorpayXClient.razorpayXContactRequests().getFirst();
        assertThat(razorpayXContactRequest.name()).isEqualTo("Caretaker " + caretakerRowId);
        assertThat(razorpayXContactRequest.referenceId()).isEqualTo(caretakerRowId.toString());
        RazorpayXFundAccountRequest razorpayXFundAccountRequest =
                fakeRazorpayXClient.razorpayXFundAccountRequests().getFirst();
        assertThat(razorpayXFundAccountRequest.contactId()).isEqualTo("cont_" + caretakerRowId);
        assertThat(razorpayXFundAccountRequest.accountType()).isEqualTo("bank_account");
        RazorpayXBankAccountRequest razorpayXBankAccountRequest = razorpayXFundAccountRequest.bankAccount();
        assertThat(razorpayXBankAccountRequest.name()).isEqualTo(ACCOUNT_HOLDER_NAME);
        assertThat(razorpayXBankAccountRequest.accountNumber()).isEqualTo(ACCOUNT_NUMBER);
        assertThat(razorpayXBankAccountRequest.ifsc()).isEqualTo(bankVerificationRequestRow.ifsc());
        RazorpayXValidationRequest razorpayXValidationRequest =
                fakeRazorpayXClient.razorpayXValidationRequests().getFirst();
        assertThat(razorpayXValidationRequest.accountNumber()).isEqualTo(BUSINESS_ACCOUNT_NUMBER);
        assertThat(razorpayXValidationRequest.amount()).isEqualTo(100L);
        assertThat(razorpayXValidationRequest.currency()).isEqualTo("INR");
        assertThat(razorpayXValidationRequest.notes())
                .isEqualTo(Map.of("bank_verification_request_id", bankVerificationRequestRow.id().toString()));
    }

    @Test
    void aSentAttemptKeepsTheVendorIdsAndWaitsForTheFirstCheck() throws Exception {
        submitPayoutAccount();
        ZonedDateTime now = ZonedDateTime.now(mutableClock);

        bankVerificationJob.processDueAttempts();

        BankVerificationRequestRow bankVerificationRequestRow = latestAttempt();
        assertThat(bankVerificationRequestRow.status()).isEqualTo("PENDING");
        assertThat(bankVerificationRequestRow.razorpayxContactId()).isEqualTo("cont_" + caretakerRow().id());
        assertThat(bankVerificationRequestRow.razorpayxFundAccountId()).startsWith("fa_");
        assertThat(bankVerificationRequestRow.razorpayxValidationId()).startsWith("fav_");
        assertThat(bankVerificationRequestRow.vendorRequestedAt()).isEqualTo(now);
        assertThat(bankVerificationRequestRow.nextCheckAt()).isEqualTo(now.plus(FIRST_CHECK_DELAY));
        assertThat(caretakerRow().bankVerificationStatus()).isEqualTo("PENDING");
    }

    @Test
    void theDepositIsSentOnlyOnce() throws Exception {
        submitPayoutAccount();

        bankVerificationJob.processDueAttempts();
        mutableClock.advance(FIRST_CHECK_DELAY);
        bankVerificationJob.processDueAttempts();
        mutableClock.advance(POLL_INTERVAL);
        bankVerificationJob.processDueAttempts();

        assertThat(fakeRazorpayXClient.razorpayXValidationRequests()).hasSize(1);
    }

    @Test
    void theOutcomeIsCheckedOnlyOnceTheFirstCheckIsDue() throws Exception {
        submitPayoutAccount();
        bankVerificationJob.processDueAttempts();
        fakeRazorpayXClient.completeValidation(
                latestAttempt().razorpayxValidationId(), FakeRazorpayXClient.ACCOUNT_STATUS_ACTIVE, null, 95.0);

        mutableClock.advance(FIRST_CHECK_DELAY.minus(Duration.ofSeconds(1)));
        bankVerificationJob.processDueAttempts();
        assertThat(latestAttempt().status()).isEqualTo("PENDING");

        mutableClock.advance(Duration.ofSeconds(1));
        bankVerificationJob.processDueAttempts();
        assertThat(latestAttempt().status()).isEqualTo("VERIFIED");
        assertThat(caretakerRow().bankVerificationStatus()).isEqualTo("VERIFIED");
    }

    @Test
    void aDepositStillRunningIsCheckedAgainAfterThePollInterval() throws Exception {
        submitPayoutAccount();
        bankVerificationJob.processDueAttempts();
        mutableClock.advance(FIRST_CHECK_DELAY);

        bankVerificationJob.processDueAttempts();

        assertThat(latestAttempt().status()).isEqualTo("PENDING");
        assertThat(latestAttempt().nextCheckAt()).isEqualTo(ZonedDateTime.now(mutableClock).plus(POLL_INTERVAL));
    }

    @Test
    void withoutAScoreTheRegisteredNameIsCompared() throws Exception {
        submitPayoutAccount();

        recordLatestValidationOutcome(FakeRazorpayXClient.ACCOUNT_STATUS_ACTIVE, "ANITA  SHARMA.", null);

        assertThat(latestAttempt().status()).isEqualTo("VERIFIED");
    }

    @Test
    void withoutAScoreOrARegisteredNameTheNameCannotBeVerified() throws Exception {
        submitPayoutAccount();

        recordLatestValidationOutcome(FakeRazorpayXClient.ACCOUNT_STATUS_ACTIVE, null, null);

        assertThat(latestAttempt().status()).isEqualTo("FAILED");
        assertThat(latestAttempt().failureReason()).isEqualTo("NAME_VERIFICATION_UNAVAILABLE");
        assertThat(caretakerRow().bankVerificationStatus()).isEqualTo("FAILED");
    }

    @Test
    void aDepositIntoAnInvalidAccountIsDepositFailed() throws Exception {
        submitPayoutAccount();

        recordLatestValidationOutcome(FakeRazorpayXClient.ACCOUNT_STATUS_INVALID, null, null);

        assertThat(latestAttempt().failureReason()).isEqualTo("DEPOSIT_FAILED");
    }

    @Test
    void aFailedDepositIsDepositFailed() throws Exception {
        submitPayoutAccount();
        bankVerificationJob.processDueAttempts();
        fakeRazorpayXClient.failValidation(latestAttempt().razorpayxValidationId());
        mutableClock.advance(FIRST_CHECK_DELAY);

        bankVerificationJob.processDueAttempts();

        assertThat(latestAttempt().status()).isEqualTo("FAILED");
        assertThat(latestAttempt().failureReason()).isEqualTo("DEPOSIT_FAILED");
    }

    @Test
    void aDecidedAttemptIsNeverCheckedAgain() throws Exception {
        submitPayoutAccount();
        recordLatestValidationOutcome(FakeRazorpayXClient.ACCOUNT_STATUS_INVALID, null, null);
        fakeRazorpayXClient.completeValidation(
                latestAttempt().razorpayxValidationId(), FakeRazorpayXClient.ACCOUNT_STATUS_ACTIVE, null, 95.0);
        mutableClock.advance(POLL_INTERVAL);

        bankVerificationJob.processDueAttempts();

        assertThat(latestAttempt().status()).isEqualTo("FAILED");
    }

    // A run that sent the Rs 1 may have died before committing; the next run must find it, not send a second one.
    @Test
    void aDepositAlreadySentForTheAttemptIsFoundInsteadOfSentAgain() throws Exception {
        submitPayoutAccount();
        String earlierValidationId = fakeRazorpayXClient.addValidationTaggedWith(latestAttempt().id());

        bankVerificationJob.processDueAttempts();

        assertThat(fakeRazorpayXClient.razorpayXValidationRequests()).isEmpty();
        BankVerificationRequestRow bankVerificationRequestRow = latestAttempt();
        assertThat(bankVerificationRequestRow.razorpayxValidationId()).isEqualTo(earlierValidationId);
        assertThat(bankVerificationRequestRow.razorpayxContactId()).isEqualTo("cont_earlier");
        assertThat(bankVerificationRequestRow.razorpayxFundAccountId()).isEqualTo("fa_earlier");
        assertThat(bankVerificationRequestRow.vendorRequestedAt()).isEqualTo(ZonedDateTime.now(mutableClock));
    }

    @Test
    void theEarlierDepositIsFoundBeyondTheFirstPage() throws Exception {
        submitPayoutAccount();
        String earlierValidationId = fakeRazorpayXClient.addValidationTaggedWith(latestAttempt().id());
        fakeRazorpayXClient.addUntaggedValidations(150);

        bankVerificationJob.processDueAttempts();

        assertThat(fakeRazorpayXClient.razorpayXValidationRequests()).isEmpty();
        assertThat(latestAttempt().razorpayxValidationId()).isEqualTo(earlierValidationId);
    }

    @Test
    void aVendorFailureLeavesTheAttemptPendingAndRetriesAfterThePollInterval() throws Exception {
        submitPayoutAccount();
        fakeRazorpayXClient.failWith(ErrorCode.EXTERNAL_SERVICE_UNAVAILABLE);

        bankVerificationJob.processDueAttempts();

        BankVerificationRequestRow bankVerificationRequestRow = latestAttempt();
        assertThat(bankVerificationRequestRow.status()).isEqualTo("PENDING");
        assertThat(bankVerificationRequestRow.vendorRequestedAt()).isNull();
        assertThat(bankVerificationRequestRow.razorpayxValidationId()).isNull();
        assertThat(bankVerificationRequestRow.nextCheckAt())
                .isEqualTo(ZonedDateTime.now(mutableClock).plus(POLL_INTERVAL));

        fakeRazorpayXClient.failWith(null);
        mutableClock.advance(POLL_INTERVAL);
        bankVerificationJob.processDueAttempts();

        assertThat(latestAttempt().razorpayxValidationId()).isNotNull();
        assertThat(fakeRazorpayXClient.razorpayXValidationRequests()).hasSize(1);
    }

    @Test
    void aVendorFailureWhileCheckingTriesAgainAfterThePollInterval() throws Exception {
        submitPayoutAccount();
        bankVerificationJob.processDueAttempts();
        mutableClock.advance(FIRST_CHECK_DELAY);
        fakeRazorpayXClient.failWith(ErrorCode.EXTERNAL_SERVICE_ERROR);

        bankVerificationJob.processDueAttempts();

        assertThat(latestAttempt().status()).isEqualTo("PENDING");
        assertThat(latestAttempt().nextCheckAt()).isEqualTo(ZonedDateTime.now(mutableClock).plus(POLL_INTERVAL));
    }

    @Test
    void oneRunHandlesAtMostTwentyAttempts() throws Exception {
        for (int index = 0; index < 21; index++) {
            UUID profileId = UUID.randomUUID();
            String phone = "+9198000000" + String.format("%02d", index);
            insertCaretakerProfile(profileId, phone);
            testDb.insertOnboardingCaretaker(profileId, 4);
            putAs(profileId, phone, PAYOUT_ACCOUNT_PATH, payoutAccountBody()).andExpect(status().isOk());
        }

        bankVerificationJob.processDueAttempts();
        assertThat(fakeRazorpayXClient.razorpayXValidationRequests()).hasSize(20);

        bankVerificationJob.processDueAttempts();
        assertThat(fakeRazorpayXClient.razorpayXValidationRequests()).hasSize(21);
    }

    @Test
    void aRunWithNothingDueDoesNothing() {
        bankVerificationJob.processDueAttempts();

        assertThat(fakeRazorpayXClient.razorpayXContactRequests()).isEmpty();
    }

    private void submitPayoutAccount() throws Exception {
        insertOnboardingCaretakerAt(4);
        putAsCaretaker(PAYOUT_ACCOUNT_PATH, payoutAccountBody()).andExpect(status().isOk());
    }

    private BankVerificationRequestRow latestAttempt() {
        return testDb.bankVerificationRequestsOf(caretakerRow().id()).getLast();
    }
}
