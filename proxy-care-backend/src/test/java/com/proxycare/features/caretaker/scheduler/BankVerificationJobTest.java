package com.proxycare.features.caretaker.scheduler;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.proxycare.common.exception.ErrorCode;
import com.proxycare.features.caretaker.controller.CaretakerControllerTestBase;
import com.proxycare.infrastructure.payout.model.BankVerification;
import com.proxycare.infrastructure.payout.model.ValidationStatus;
import com.proxycare.infrastructure.payout.razorpayx.dto.request.RazorpayXBankAccountRequest;
import com.proxycare.infrastructure.payout.razorpayx.dto.request.RazorpayXContactRequest;
import com.proxycare.infrastructure.payout.razorpayx.dto.request.RazorpayXFundAccountRequest;
import com.proxycare.infrastructure.payout.razorpayx.dto.request.RazorpayXValidationRequest;
import com.proxycare.support.BankVerificationRequestRow;
import com.proxycare.support.FakeRazorpayXClient;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.time.Duration;
import java.time.ZonedDateTime;
import java.util.Map;
import java.util.UUID;
import javax.sql.DataSource;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Timeout;
import org.springframework.beans.factory.annotation.Autowired;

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
    // Not base64, so no key decrypts it: loading the attempt fails.
    private static final String UNDECRYPTABLE_ACCOUNT_NUMBER = "not-a-ciphertext";

    // A deposit a second, overlapping run reports for the same attempt.
    private static final BankVerification SECOND_BANK_VERIFICATION = new BankVerification(
            "cont_second", "fa_second", "fav_second", ValidationStatus.IN_PROGRESS, null, null, null);

    @Autowired
    private DataSource dataSource;

    @Autowired
    private BankVerificationAttemptStore bankVerificationAttemptStore;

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
        testDb.markVendorRequestStarted(latestAttempt().id(), ZonedDateTime.now(mutableClock));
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
        testDb.markVendorRequestStarted(latestAttempt().id(), ZonedDateTime.now(mutableClock));
        String earlierValidationId = fakeRazorpayXClient.addValidationTaggedWith(latestAttempt().id());
        fakeRazorpayXClient.addUntaggedValidations(150);

        bankVerificationJob.processDueAttempts();

        assertThat(fakeRazorpayXClient.razorpayXValidationRequests()).isEmpty();
        assertThat(latestAttempt().razorpayxValidationId()).isEqualTo(earlierValidationId);
    }

    // A first send has nothing to look for: no earlier run started asking the vendor.
    @Test
    void aNewAttemptIsSentWithoutLookingForAnEarlierDeposit() throws Exception {
        submitPayoutAccount();

        bankVerificationJob.processDueAttempts();

        assertThat(fakeRazorpayXClient.listValidationsCalls()).isZero();
        assertThat(fakeRazorpayXClient.razorpayXValidationRequests()).hasSize(1);
    }

    // The marker is committed before the vendor is called, so a send that failed midway is looked up next time.
    @Test
    void aSendThatMayHaveReachedTheVendorIsLookedUpBeforeSendingAgain() throws Exception {
        submitPayoutAccount();
        fakeRazorpayXClient.failWith(ErrorCode.EXTERNAL_SERVICE_UNAVAILABLE);

        bankVerificationJob.processDueAttempts();

        assertThat(latestAttempt().vendorRequestStartedAt()).isEqualTo(ZonedDateTime.now(mutableClock));
        fakeRazorpayXClient.failWith(null);
        mutableClock.advance(POLL_INTERVAL);
        bankVerificationJob.processDueAttempts();

        assertThat(fakeRazorpayXClient.listValidationsCalls()).isEqualTo(1);
        assertThat(fakeRazorpayXClient.razorpayXValidationRequests()).hasSize(1);
        assertThat(latestAttempt().razorpayxValidationId()).isNotNull();
    }

    // C6 Bank check failed: a request RazorpayX refuses (4xx) never succeeds on retry, so the caretaker can resubmit.
    @Test
    void aRequestTheVendorRejectsFailsTheAttemptAsDepositFailed() throws Exception {
        submitPayoutAccount();
        fakeRazorpayXClient.rejectRequests();

        bankVerificationJob.processDueAttempts();

        BankVerificationRequestRow bankVerificationRequestRow = latestAttempt();
        assertThat(bankVerificationRequestRow.status()).isEqualTo("FAILED");
        assertThat(bankVerificationRequestRow.failureReason()).isEqualTo("DEPOSIT_FAILED");
        assertThat(caretakerRow().bankVerificationStatus()).isEqualTo("FAILED");
        putAsCaretaker(PAYOUT_ACCOUNT_PATH, payoutAccountBody()).andExpect(status().isOk());
    }

    @Test
    void anAttemptThatCannotBeProcessedDoesNotHoldUpTheOthers() throws Exception {
        insertOnboardingCaretakerAt(4);
        UUID unreadableAttemptId = testDb.insertPendingBankVerificationRequest(
                caretakerRow().id(), UNDECRYPTABLE_ACCOUNT_NUMBER, ZonedDateTime.now(mutableClock).minusMinutes(1));
        UUID otherCaretakerId = submitPayoutAccountAsAnotherCaretaker();

        bankVerificationJob.processDueAttempts();

        assertThat(fakeRazorpayXClient.razorpayXValidationRequests()).singleElement()
                .satisfies(razorpayXValidationRequest -> assertThat(razorpayXValidationRequest.notes()).containsEntry(
                        "bank_verification_request_id", latestAttemptOf(otherCaretakerId).id().toString()));
        BankVerificationRequestRow unreadableAttempt = latestAttempt();
        assertThat(unreadableAttempt.id()).isEqualTo(unreadableAttemptId);
        assertThat(unreadableAttempt.status()).isEqualTo("PENDING");
        assertThat(unreadableAttempt.nextCheckAt()).isEqualTo(ZonedDateTime.now(mutableClock).plus(POLL_INTERVAL));
    }

    // Several app instances run the job: an attempt another instance holds is left to it.
    @Test
    @Timeout(value = 30, threadMode = Timeout.ThreadMode.SEPARATE_THREAD)
    void aDueAttemptLockedByAnotherInstanceIsSkipped() throws Exception {
        submitPayoutAccount();
        UUID otherCaretakerId = submitPayoutAccountAsAnotherCaretaker();
        UUID lockedAttemptId = latestAttempt().id();

        try (Connection connection = dataSource.getConnection()) {
            connection.setAutoCommit(false);
            try (PreparedStatement preparedStatement = connection.prepareStatement(
                    "select id from bank_verification_requests where id = ? for update")) {
                preparedStatement.setObject(1, lockedAttemptId);
                preparedStatement.executeQuery().close();
            }

            bankVerificationJob.processDueAttempts();

            connection.rollback();
        }

        assertThat(latestAttempt().vendorRequestedAt()).isNull();
        assertThat(fakeRazorpayXClient.razorpayXValidationRequests()).singleElement()
                .satisfies(razorpayXValidationRequest -> assertThat(razorpayXValidationRequest.notes()).containsEntry(
                        "bank_verification_request_id", latestAttemptOf(otherCaretakerId).id().toString()));
        bankVerificationJob.processDueAttempts();
        assertThat(latestAttempt().vendorRequestedAt()).isNotNull();
    }

    // A run whose claim ran out while its vendor calls were in flight must not replace the deposit already recorded.
    @Test
    void aSecondRecordedDepositNeverReplacesTheFirst() throws Exception {
        submitPayoutAccount();
        bankVerificationJob.processDueAttempts();
        BankVerificationRequestRow firstRecordedAttempt = latestAttempt();
        mutableClock.advance(POLL_INTERVAL);

        bankVerificationAttemptStore.recordRequestedVerification(firstRecordedAttempt.id(), SECOND_BANK_VERIFICATION);

        BankVerificationRequestRow bankVerificationRequestRow = latestAttempt();
        assertThat(bankVerificationRequestRow.razorpayxValidationId())
                .isEqualTo(firstRecordedAttempt.razorpayxValidationId());
        assertThat(bankVerificationRequestRow.razorpayxContactId()).isEqualTo(firstRecordedAttempt.razorpayxContactId());
        assertThat(bankVerificationRequestRow.razorpayxFundAccountId())
                .isEqualTo(firstRecordedAttempt.razorpayxFundAccountId());
        assertThat(bankVerificationRequestRow.vendorRequestedAt()).isEqualTo(firstRecordedAttempt.vendorRequestedAt());
        assertThat(bankVerificationRequestRow.nextCheckAt()).isEqualTo(firstRecordedAttempt.nextCheckAt());
    }

    @Test
    void aDepositRecordedAfterTheAttemptWasDecidedIsIgnored() throws Exception {
        submitPayoutAccount();
        fakeRazorpayXClient.rejectRequests();
        bankVerificationJob.processDueAttempts();
        UUID decidedAttemptId = latestAttempt().id();

        bankVerificationAttemptStore.recordRequestedVerification(decidedAttemptId, SECOND_BANK_VERIFICATION);

        BankVerificationRequestRow bankVerificationRequestRow = latestAttempt();
        assertThat(bankVerificationRequestRow.status()).isEqualTo("FAILED");
        assertThat(bankVerificationRequestRow.razorpayxValidationId()).isNull();
        assertThat(bankVerificationRequestRow.vendorRequestedAt()).isNull();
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

    private BankVerificationRequestRow latestAttemptOf(UUID profileId) {
        return testDb.bankVerificationRequestsOf(testDb.caretakerOf(profileId).id()).getLast();
    }

    /** Another caretaker's attempt, due now. Returns that caretaker's profile id. */
    private UUID submitPayoutAccountAsAnotherCaretaker() throws Exception {
        UUID otherCaretakerId = UUID.randomUUID();
        insertCaretakerProfile(otherCaretakerId, OTHER_PHONE);
        testDb.insertOnboardingCaretaker(otherCaretakerId, 4);
        putAs(otherCaretakerId, OTHER_PHONE, PAYOUT_ACCOUNT_PATH, payoutAccountBody()).andExpect(status().isOk());
        return otherCaretakerId;
    }
}
