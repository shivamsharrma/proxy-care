package com.proxycare.infrastructure.payout.razorpayx.mapper;

import com.proxycare.infrastructure.payout.model.AccountStatus;
import com.proxycare.infrastructure.payout.model.BankVerification;
import com.proxycare.infrastructure.payout.model.BankVerificationCommand;
import com.proxycare.infrastructure.payout.model.ValidationStatus;
import com.proxycare.infrastructure.payout.razorpayx.dto.request.RazorpayXBankAccountRequest;
import com.proxycare.infrastructure.payout.razorpayx.dto.request.RazorpayXContactRequest;
import com.proxycare.infrastructure.payout.razorpayx.dto.request.RazorpayXFundAccountReference;
import com.proxycare.infrastructure.payout.razorpayx.dto.request.RazorpayXFundAccountRequest;
import com.proxycare.infrastructure.payout.razorpayx.dto.request.RazorpayXValidationRequest;
import com.proxycare.infrastructure.payout.razorpayx.dto.response.RazorpayXValidationResponse;
import java.util.Locale;
import java.util.Map;
import java.util.UUID;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.Named;

@Mapper
public interface RazorpayXMapper {

    String STATUS_COMPLETED = "completed";
    String STATUS_FAILED = "failed";
    String ACCOUNT_STATUS_ACTIVE = "active";
    String ACCOUNT_STATUS_INVALID = "invalid";
    String CONTACT_NAME_PREFIX = "Caretaker ";
    String ACCOUNT_TYPE_BANK_ACCOUNT = "bank_account";
    long TEST_DEPOSIT_PAISE = 100L;
    String CURRENCY_INR = "INR";
    String REQUEST_ID_NOTE = "bank_verification_request_id";

    @Mapping(target = "contactId", source = "fundAccount.contactId")
    @Mapping(target = "fundAccountId", source = "fundAccount.id")
    @Mapping(target = "validationId", source = "id")
    @Mapping(target = "validationStatus", source = "status", qualifiedByName = "toValidationStatus")
    @Mapping(target = "accountStatus", source = "results.accountStatus", qualifiedByName = "toAccountStatus")
    @Mapping(target = "registeredName", source = "results.registeredName")
    @Mapping(target = "nameMatchScore", source = "results.nameMatchScore")
    BankVerification toBankVerification(RazorpayXValidationResponse razorpayXValidationResponse);

    @Mapping(target = "contactId", source = "contactId")
    @Mapping(target = "fundAccountId", source = "fundAccountId")
    @Mapping(target = "validationId", source = "razorpayXValidationResponse.id")
    @Mapping(target = "validationStatus", source = "razorpayXValidationResponse.status",
            qualifiedByName = "toValidationStatus")
    @Mapping(target = "accountStatus", source = "razorpayXValidationResponse.results.accountStatus",
            qualifiedByName = "toAccountStatus")
    @Mapping(target = "registeredName", source = "razorpayXValidationResponse.results.registeredName")
    @Mapping(target = "nameMatchScore", source = "razorpayXValidationResponse.results.nameMatchScore")
    BankVerification toBankVerification(
            String contactId, String fundAccountId, RazorpayXValidationResponse razorpayXValidationResponse);

    @Mapping(target = "name", source = "accountHolderName")
    RazorpayXBankAccountRequest toRazorpayXBankAccountRequest(BankVerificationCommand bankVerificationCommand);

    @Mapping(target = "contactId", source = "contactId")
    @Mapping(target = "accountType", constant = ACCOUNT_TYPE_BANK_ACCOUNT)
    @Mapping(target = "bankAccount", source = "bankVerificationCommand")
    RazorpayXFundAccountRequest toRazorpayXFundAccountRequest(
            String contactId, BankVerificationCommand bankVerificationCommand);

    // Only our ids go into the contact: no name, phone or email of the caretaker (one contact per caretaker).
    default RazorpayXContactRequest toRazorpayXContactRequest(UUID caretakerId) {
        return new RazorpayXContactRequest(CONTACT_NAME_PREFIX + caretakerId, caretakerId.toString());
    }

    default RazorpayXValidationRequest toRazorpayXValidationRequest(
            String businessAccountNumber, String fundAccountId, UUID verificationRequestId) {
        return new RazorpayXValidationRequest(
                businessAccountNumber,
                new RazorpayXFundAccountReference(fundAccountId),
                TEST_DEPOSIT_PAISE,
                CURRENCY_INR,
                Map.of(REQUEST_ID_NOTE, verificationRequestId.toString()));
    }

    // "created" and anything new count as still running.
    @Named("toValidationStatus")
    default ValidationStatus toValidationStatus(String status) {
        String lowerCaseStatus = status == null ? null : status.toLowerCase(Locale.ROOT);
        if (STATUS_COMPLETED.equals(lowerCaseStatus)) {
            return ValidationStatus.COMPLETED;
        }
        return STATUS_FAILED.equals(lowerCaseStatus) ? ValidationStatus.FAILED : ValidationStatus.IN_PROGRESS;
    }

    @Named("toAccountStatus")
    default AccountStatus toAccountStatus(String accountStatus) {
        String lowerCaseAccountStatus = accountStatus == null ? null : accountStatus.toLowerCase(Locale.ROOT);
        if (ACCOUNT_STATUS_ACTIVE.equals(lowerCaseAccountStatus)) {
            return AccountStatus.ACTIVE;
        }
        return ACCOUNT_STATUS_INVALID.equals(lowerCaseAccountStatus) ? AccountStatus.INVALID : AccountStatus.UNKNOWN;
    }
}
