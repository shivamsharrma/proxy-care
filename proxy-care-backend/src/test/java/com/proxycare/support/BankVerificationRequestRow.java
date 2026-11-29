package com.proxycare.support;

import java.time.ZonedDateTime;
import java.util.UUID;

/**
 * A bank_verification_requests row as stored, read by {@link TestDb#bankVerificationRequestsOf(UUID)}. The statuses
 * are the enum names; {@code accountNumberEncrypted} is the column as stored, never the plain number.
 */
public record BankVerificationRequestRow(
        UUID id,
        String status,
        String failureReason,
        String accountHolderName,
        String accountNumberEncrypted,
        String accountLast4,
        String ifsc,
        String bankName,
        String bankBranch,
        String razorpayxContactId,
        String razorpayxFundAccountId,
        String razorpayxValidationId,
        ZonedDateTime vendorRequestedAt,
        ZonedDateTime vendorRequestStartedAt,
        ZonedDateTime nextCheckAt) {}
