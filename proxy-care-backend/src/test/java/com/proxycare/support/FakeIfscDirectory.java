package com.proxycare.support;

import com.proxycare.common.exception.ErrorCode;
import com.proxycare.infrastructure.bank.gateway.IIfscDirectory;
import com.proxycare.infrastructure.bank.model.BankBranch;
import com.proxycare.infrastructure.bank.razorpay.exception.RazorpayIfscException;
import java.util.HashMap;
import java.util.Map;
import java.util.Optional;

/**
 * The IFSC directory in integration tests: knows {@link #KNOWN_IFSC} after every reset, nothing else unless a test
 * adds it. {@link #failWith(ErrorCode)} makes every lookup throw like an unreachable or failing directory.
 */
public class FakeIfscDirectory implements IIfscDirectory {

    public static final String KNOWN_IFSC = "HDFC0001234";
    public static final String KNOWN_BANK_NAME = "HDFC Bank";
    public static final String KNOWN_BRANCH = "Andheri East";

    private final Map<String, BankBranch> bankBranches = new HashMap<>();
    private ErrorCode failureErrorCode;

    public FakeIfscDirectory() {
        reset();
    }

    @Override
    public synchronized Optional<BankBranch> findByIfsc(String ifsc) {
        if (failureErrorCode != null) {
            throw new RazorpayIfscException(failureErrorCode, new IllegalStateException("fake IFSC directory failure"));
        }
        return Optional.ofNullable(bankBranches.get(ifsc));
    }

    public synchronized void add(BankBranch bankBranch) {
        bankBranches.put(bankBranch.ifsc(), bankBranch);
    }

    public synchronized void failWith(ErrorCode errorCode) {
        failureErrorCode = errorCode;
    }

    public synchronized void reset() {
        bankBranches.clear();
        bankBranches.put(KNOWN_IFSC, new BankBranch(KNOWN_IFSC, KNOWN_BANK_NAME, KNOWN_BRANCH));
        failureErrorCode = null;
    }
}
