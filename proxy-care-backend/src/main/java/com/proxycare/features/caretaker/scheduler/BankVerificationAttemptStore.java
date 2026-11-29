package com.proxycare.features.caretaker.scheduler;

import com.proxycare.features.caretaker.config.BankVerificationJobProperties;
import com.proxycare.features.caretaker.entity.BankVerificationRequestEntity;
import com.proxycare.features.caretaker.enums.BankVerificationStatus;
import com.proxycare.features.caretaker.repository.BankVerificationRequestRepository;
import com.proxycare.features.caretaker.service.BankVerificationOutcomeRecorder;
import com.proxycare.infrastructure.payout.model.BankVerification;
import com.proxycare.infrastructure.payout.model.BankVerificationVerdict;
import java.time.Clock;
import java.time.ZonedDateTime;
import java.util.Optional;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * The database steps of one penny-drop attempt for BankVerificationJob, each its own short transaction, so no row
 * lock or open transaction spans a vendor call.
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class BankVerificationAttemptStore {

    private final BankVerificationRequestRepository bankVerificationRequestRepository;
    private final BankVerificationOutcomeRecorder bankVerificationOutcomeRecorder;
    private final BankVerificationJobProperties bankVerificationJobProperties;
    private final Clock clock;

    /**
     * Claims the most overdue PENDING attempt by moving its next check one poll interval ahead: other job instances
     * leave it alone meanwhile, and if this run fails on it, that is when it is tried again. Empty when none is due.
     */
    @Transactional
    public Optional<UUID> claimNextDueAttempt() {
        ZonedDateTime now = ZonedDateTime.now(clock);
        Optional<UUID> dueBankVerificationRequestId =
                bankVerificationRequestRepository.lockNextDueId(BankVerificationStatus.PENDING.name(), now);
        dueBankVerificationRequestId.ifPresent(bankVerificationRequestId -> bankVerificationRequestRepository
                .updateNextCheckAt(bankVerificationRequestId, now.plus(bankVerificationJobProperties.pollInterval())));
        return dueBankVerificationRequestId;
    }

    /** The attempt, unless it was decided meanwhile (e.g. by the webhook). */
    @Transactional(readOnly = true)
    public Optional<BankVerificationRequestEntity> findPendingAttempt(UUID bankVerificationRequestId) {
        return bankVerificationRequestRepository.findById(bankVerificationRequestId)
                .filter(bankVerificationRequestEntity ->
                        bankVerificationRequestEntity.getStatus() == BankVerificationStatus.PENDING);
    }

    /** Committed before the vendor is first asked, so a later run knows a deposit may already have been sent. */
    @Transactional
    public void markVendorRequestStarted(UUID bankVerificationRequestId) {
        BankVerificationRequestEntity bankVerificationRequestEntity = findAttempt(bankVerificationRequestId);
        bankVerificationRequestEntity.setVendorRequestStartedAt(ZonedDateTime.now(clock));
        bankVerificationRequestRepository.save(bankVerificationRequestEntity);
    }

    /**
     * The first deposit recorded for the attempt wins: a later run (one whose claim ran out mid-call) never replaces
     * its ids, and an attempt decided meanwhile is left alone.
     */
    @Transactional
    public void recordRequestedVerification(UUID bankVerificationRequestId, BankVerification bankVerification) {
        BankVerificationRequestEntity bankVerificationRequestEntity = findAttempt(bankVerificationRequestId);
        if (isRequestedOrDecided(bankVerificationRequestEntity)) {
            log.warn("Bank verification already requested or decided, later deposit not recorded "
                    + "bankVerificationRequestId={}", bankVerificationRequestId);
            return;
        }

        ZonedDateTime now = ZonedDateTime.now(clock);
        bankVerificationRequestEntity.setRazorpayxContactId(bankVerification.contactId());
        bankVerificationRequestEntity.setRazorpayxFundAccountId(bankVerification.fundAccountId());
        bankVerificationRequestEntity.setRazorpayxValidationId(bankVerification.validationId());
        bankVerificationRequestEntity.setVendorRequestedAt(now);
        bankVerificationRequestEntity.setNextCheckAt(now.plus(bankVerificationJobProperties.firstCheckDelay()));
        bankVerificationOutcomeRecorder.recordOutcome(bankVerificationRequestEntity, bankVerification);
        bankVerificationRequestRepository.save(bankVerificationRequestEntity);
    }

    @Transactional
    public void recordCheckedVerification(UUID bankVerificationRequestId, BankVerification bankVerification) {
        bankVerificationOutcomeRecorder.recordOutcome(findAttempt(bankVerificationRequestId), bankVerification);
    }

    /** The verifier refused to send the deposit, so the account can't be verified: the attempt fails. */
    @Transactional
    public void recordRejectedRequest(UUID bankVerificationRequestId) {
        bankVerificationOutcomeRecorder.recordVerdict(
                findAttempt(bankVerificationRequestId), BankVerificationVerdict.DEPOSIT_FAILED);
    }

    private static boolean isRequestedOrDecided(BankVerificationRequestEntity bankVerificationRequestEntity) {
        return bankVerificationRequestEntity.getVendorRequestedAt() != null
                || bankVerificationRequestEntity.getStatus() != BankVerificationStatus.PENDING;
    }

    private BankVerificationRequestEntity findAttempt(UUID bankVerificationRequestId) {
        return bankVerificationRequestRepository.findById(bankVerificationRequestId).orElseThrow();
    }
}
