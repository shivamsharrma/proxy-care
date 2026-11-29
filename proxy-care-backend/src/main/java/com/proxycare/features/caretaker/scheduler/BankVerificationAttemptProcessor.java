package com.proxycare.features.caretaker.scheduler;

import com.proxycare.common.exception.SystemException;
import com.proxycare.features.caretaker.entity.BankVerificationRequestEntity;
import com.proxycare.infrastructure.payout.exception.BankVerificationRejectedException;
import com.proxycare.infrastructure.payout.gateway.IBankVerificationService;
import com.proxycare.infrastructure.payout.model.BankVerification;
import com.proxycare.infrastructure.payout.model.BankVerificationCommand;
import java.util.Optional;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

/**
 * Moves one claimed penny-drop attempt forward for BankVerificationJob: sends the Rs 1 once, or checks one already
 * sent. The vendor is called outside any transaction; BankVerificationAttemptStore commits the steps around it.
 * <p>
 * Never two deposits for one attempt: {@code vendor_request_started_at} is committed before the first send. Only
 * when it is already set (a run that may have sent a deposit died before committing {@code vendor_requested_at}) is
 * the deposit looked up at the vendor before sending.
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class BankVerificationAttemptProcessor {

    private final BankVerificationAttemptStore bankVerificationAttemptStore;
    private final IBankVerificationService bankVerificationService;

    public void processAttempt(UUID bankVerificationRequestId) {
        Optional<BankVerificationRequestEntity> pendingBankVerificationRequestEntity =
                bankVerificationAttemptStore.findPendingAttempt(bankVerificationRequestId);
        if (pendingBankVerificationRequestEntity.isEmpty()) {
            return;
        }

        BankVerificationRequestEntity bankVerificationRequestEntity = pendingBankVerificationRequestEntity.get();
        try {
            if (bankVerificationRequestEntity.getVendorRequestedAt() == null) {
                requestVerificationOnce(bankVerificationRequestEntity);
            } else {
                checkVerification(bankVerificationRequestEntity);
            }
        } catch (SystemException systemException) {
            // Ids and the code only: the vendor's exception text may hold request details. The claim already moved
            // the attempt's next check, which is the retry.
            log.warn("Bank verification vendor call failed bankVerificationRequestId={} code={}",
                    bankVerificationRequestId, systemException.getErrorCode());
        }
    }

    private void requestVerificationOnce(BankVerificationRequestEntity bankVerificationRequestEntity) {
        UUID bankVerificationRequestId = bankVerificationRequestEntity.getId();
        boolean depositMayAlreadyBeSent = bankVerificationRequestEntity.getVendorRequestStartedAt() != null;
        if (!depositMayAlreadyBeSent) {
            bankVerificationAttemptStore.markVendorRequestStarted(bankVerificationRequestId);
        }

        Optional<BankVerification> earlierBankVerification = depositMayAlreadyBeSent
                ? bankVerificationService.findVerificationByRequestId(bankVerificationRequestId)
                : Optional.empty();
        try {
            BankVerification bankVerification = earlierBankVerification.orElseGet(() ->
                    bankVerificationService.requestVerification(
                            buildBankVerificationCommand(bankVerificationRequestEntity)));
            bankVerificationAttemptStore.recordRequestedVerification(bankVerificationRequestId, bankVerification);
            log.info("Bank verification requested bankVerificationRequestId={}", bankVerificationRequestId);
        } catch (BankVerificationRejectedException bankVerificationRejectedException) {
            bankVerificationAttemptStore.recordRejectedRequest(bankVerificationRequestId);
            log.info("Bank verification request rejected bankVerificationRequestId={}", bankVerificationRequestId);
        }
    }

    private void checkVerification(BankVerificationRequestEntity bankVerificationRequestEntity) {
        BankVerification bankVerification =
                bankVerificationService.fetchVerification(bankVerificationRequestEntity.getRazorpayxValidationId());
        bankVerificationAttemptStore.recordCheckedVerification(bankVerificationRequestEntity.getId(), bankVerification);
    }

    private static BankVerificationCommand buildBankVerificationCommand(
            BankVerificationRequestEntity bankVerificationRequestEntity) {
        return new BankVerificationCommand(
                bankVerificationRequestEntity.getId(),
                bankVerificationRequestEntity.getCaretakerId(),
                bankVerificationRequestEntity.getAccountHolderName(),
                bankVerificationRequestEntity.getAccountNumber(),
                bankVerificationRequestEntity.getIfsc());
    }
}
