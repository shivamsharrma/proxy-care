package com.proxycare.infrastructure.payout.exception;

import com.proxycare.common.exception.ErrorCode;
import com.proxycare.common.exception.SystemException;

/**
 * The bank verifier refused to send the test deposit for this account, so no deposit was sent and retrying won't
 * help: the attempt has failed. Any other SystemException from the verifier is worth retrying.
 */
public class BankVerificationRejectedException extends SystemException {

    private static final String MESSAGE = "The bank account could not be verified.";

    public BankVerificationRejectedException(Throwable cause) {
        super(ErrorCode.EXTERNAL_SERVICE_ERROR, MESSAGE, cause);
    }
}
