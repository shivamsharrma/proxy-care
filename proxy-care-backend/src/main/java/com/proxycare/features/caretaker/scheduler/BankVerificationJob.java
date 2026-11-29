package com.proxycare.features.caretaker.scheduler;

import com.proxycare.features.caretaker.config.BankVerificationJobProperties;
import java.util.Optional;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/**
 * Sends the Rs 1 test deposit for new payout account attempts and checks pending ones when the webhook hasn't
 * answered, every {@code proxycare.bank-verification.job-delay}. Safe on several instances (attempts are claimed
 * with SKIP LOCKED). Tests turn scheduling off and call {@link #processDueAttempts()} directly.
 */
@Component
@RequiredArgsConstructor
@Slf4j
public class BankVerificationJob {

    private final BankVerificationAttemptStore bankVerificationAttemptStore;
    private final BankVerificationAttemptProcessor bankVerificationAttemptProcessor;
    private final BankVerificationJobProperties bankVerificationJobProperties;

    @Scheduled(
            fixedDelayString = "${proxycare.bank-verification.job-delay:PT15S}",
            initialDelayString = "${proxycare.bank-verification.job-delay:PT15S}")
    public void processDueAttempts() {
        for (int processedAttempts = 0; processedAttempts < bankVerificationJobProperties.batchSize(); processedAttempts++) {
            Optional<UUID> dueBankVerificationRequestId = claimNextDueAttempt();
            if (dueBankVerificationRequestId.isEmpty()) {
                return;
            }
            processClaimedAttempt(dueBankVerificationRequestId.get());
        }
    }

    // Only the exception type is logged: a database error's text can quote the whole row (holder name, encrypted
    // number), and a vendor's can quote the request.
    private Optional<UUID> claimNextDueAttempt() {
        try {
            return bankVerificationAttemptStore.claimNextDueAttempt();
        } catch (RuntimeException runtimeException) {
            log.error("Bank verification run stopped exception={}", runtimeException.getClass().getName());
            return Optional.empty();
        }
    }

    // One attempt that fails (e.g. a row that can't be decrypted) never holds up the others: its claim already moved
    // its next check a poll interval ahead, so the run goes on to the next due attempt.
    private void processClaimedAttempt(UUID bankVerificationRequestId) {
        try {
            bankVerificationAttemptProcessor.processAttempt(bankVerificationRequestId);
        } catch (RuntimeException runtimeException) {
            log.error("Bank verification attempt failed bankVerificationRequestId={} exception={}",
                    bankVerificationRequestId, runtimeException.getClass().getName());
        }
    }
}
