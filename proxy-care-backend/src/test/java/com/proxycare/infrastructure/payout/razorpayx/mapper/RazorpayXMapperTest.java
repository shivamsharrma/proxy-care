package com.proxycare.infrastructure.payout.razorpayx.mapper;

import static org.assertj.core.api.Assertions.assertThat;

import com.proxycare.infrastructure.payout.model.AccountStatus;
import com.proxycare.infrastructure.payout.model.BankVerification;
import com.proxycare.infrastructure.payout.model.BankVerificationCommand;
import com.proxycare.infrastructure.payout.model.ValidationStatus;
import com.proxycare.infrastructure.payout.razorpayx.dto.request.RazorpayXContactRequest;
import com.proxycare.infrastructure.payout.razorpayx.dto.request.RazorpayXFundAccountRequest;
import com.proxycare.infrastructure.payout.razorpayx.dto.request.RazorpayXValidationRequest;
import com.proxycare.infrastructure.payout.razorpayx.dto.response.RazorpayXFundAccountResponse;
import com.proxycare.infrastructure.payout.razorpayx.dto.response.RazorpayXValidationResponse;
import com.proxycare.infrastructure.payout.razorpayx.dto.response.RazorpayXValidationResults;
import java.util.Map;
import java.util.UUID;
import org.junit.jupiter.api.Test;

class RazorpayXMapperTest {

    private static final UUID CARETAKER_ID = UUID.fromString("11111111-1111-1111-1111-111111111111");
    private static final UUID VERIFICATION_REQUEST_ID = UUID.fromString("22222222-2222-2222-2222-222222222222");

    private final RazorpayXMapper razorpayXMapper = new RazorpayXMapperImpl();

    // ---- requests ----

    // Only our ids go into the contact, never the caretaker's name or phone.
    @Test
    void contactRequestCarriesOnlyTheCaretakerId() {
        RazorpayXContactRequest razorpayXContactRequest = razorpayXMapper.toRazorpayXContactRequest(CARETAKER_ID);

        assertThat(razorpayXContactRequest.name()).isEqualTo("Caretaker " + CARETAKER_ID);
        assertThat(razorpayXContactRequest.referenceId()).isEqualTo(CARETAKER_ID.toString());
    }

    @Test
    void fundAccountRequestIsABankAccountOfTheHolder() {
        BankVerificationCommand bankVerificationCommand = new BankVerificationCommand(
                VERIFICATION_REQUEST_ID, CARETAKER_ID, "Anita Sharma", "50100123456789", "HDFC0001234");

        RazorpayXFundAccountRequest razorpayXFundAccountRequest =
                razorpayXMapper.toRazorpayXFundAccountRequest("cont_1", bankVerificationCommand);

        assertThat(razorpayXFundAccountRequest.contactId()).isEqualTo("cont_1");
        assertThat(razorpayXFundAccountRequest.accountType()).isEqualTo("bank_account");
        assertThat(razorpayXFundAccountRequest.bankAccount().name()).isEqualTo("Anita Sharma");
        assertThat(razorpayXFundAccountRequest.bankAccount().accountNumber()).isEqualTo("50100123456789");
        assertThat(razorpayXFundAccountRequest.bankAccount().ifsc()).isEqualTo("HDFC0001234");
    }

    @Test
    void validationRequestSendsOneRupeeTaggedWithTheAttemptId() {
        RazorpayXValidationRequest razorpayXValidationRequest =
                razorpayXMapper.toRazorpayXValidationRequest("2323230000000000", "fa_1", VERIFICATION_REQUEST_ID);

        assertThat(razorpayXValidationRequest.accountNumber()).isEqualTo("2323230000000000");
        assertThat(razorpayXValidationRequest.fundAccount().id()).isEqualTo("fa_1");
        assertThat(razorpayXValidationRequest.amount()).isEqualTo(100L);
        assertThat(razorpayXValidationRequest.currency()).isEqualTo("INR");
        assertThat(razorpayXValidationRequest.notes())
                .isEqualTo(Map.of("bank_verification_request_id", VERIFICATION_REQUEST_ID.toString()));
    }

    // The account number and holder name never reach a log line through toString.
    @Test
    void requestsHidePersonalDataFromToString() {
        BankVerificationCommand bankVerificationCommand = new BankVerificationCommand(
                VERIFICATION_REQUEST_ID, CARETAKER_ID, "Anita Sharma", "50100123456789", "HDFC0001234");

        String fundAccountRequestText =
                razorpayXMapper.toRazorpayXFundAccountRequest("cont_1", bankVerificationCommand).toString();

        assertThat(fundAccountRequestText).doesNotContain("50100123456789").doesNotContain("Anita");
    }

    // ---- validation responses ----

    @Test
    void completedValidationIsMappedWithItsResultsAndIds() {
        BankVerification bankVerification = razorpayXMapper.toBankVerification(validationResponse(
                "completed", new RazorpayXValidationResults("active", "ANITA SHARMA", 92.5)));

        assertThat(bankVerification.contactId()).isEqualTo("cont_1");
        assertThat(bankVerification.fundAccountId()).isEqualTo("fa_1");
        assertThat(bankVerification.validationId()).isEqualTo("fav_1");
        assertThat(bankVerification.validationStatus()).isEqualTo(ValidationStatus.COMPLETED);
        assertThat(bankVerification.accountStatus()).isEqualTo(AccountStatus.ACTIVE);
        assertThat(bankVerification.registeredName()).isEqualTo("ANITA SHARMA");
        assertThat(bankVerification.nameMatchScore()).isEqualTo(92.5);
    }

    @Test
    void theGivenContactAndFundAccountIdsWinOverTheResponse() {
        RazorpayXValidationResponse razorpayXValidationResponse =
                new RazorpayXValidationResponse("fav_1", "created", null, null, null);

        BankVerification bankVerification =
                razorpayXMapper.toBankVerification("cont_2", "fa_2", razorpayXValidationResponse);

        assertThat(bankVerification.contactId()).isEqualTo("cont_2");
        assertThat(bankVerification.fundAccountId()).isEqualTo("fa_2");
        assertThat(bankVerification.validationId()).isEqualTo("fav_1");
        assertThat(bankVerification.validationStatus()).isEqualTo(ValidationStatus.IN_PROGRESS);
        assertThat(bankVerification.accountStatus()).isEqualTo(AccountStatus.UNKNOWN);
    }

    @Test
    void aValidationWithoutResultsOrFundAccountHasNoneOfTheirFields() {
        BankVerification bankVerification =
                razorpayXMapper.toBankVerification(new RazorpayXValidationResponse("fav_1", "failed", null, null, null));

        assertThat(bankVerification.validationStatus()).isEqualTo(ValidationStatus.FAILED);
        assertThat(bankVerification.contactId()).isNull();
        assertThat(bankVerification.fundAccountId()).isNull();
        assertThat(bankVerification.registeredName()).isNull();
        assertThat(bankVerification.nameMatchScore()).isNull();
    }

    @Test
    void statusesAreReadIgnoringCaseAndAnythingElseIsStillRunning() {
        assertThat(razorpayXMapper.toValidationStatus("COMPLETED")).isEqualTo(ValidationStatus.COMPLETED);
        assertThat(razorpayXMapper.toValidationStatus("Failed")).isEqualTo(ValidationStatus.FAILED);
        assertThat(razorpayXMapper.toValidationStatus("created")).isEqualTo(ValidationStatus.IN_PROGRESS);
        assertThat(razorpayXMapper.toValidationStatus("something_new")).isEqualTo(ValidationStatus.IN_PROGRESS);
        assertThat(razorpayXMapper.toValidationStatus(null)).isEqualTo(ValidationStatus.IN_PROGRESS);
    }

    @Test
    void accountStatusesAreReadIgnoringCaseAndAnythingElseIsUnknown() {
        assertThat(razorpayXMapper.toAccountStatus("ACTIVE")).isEqualTo(AccountStatus.ACTIVE);
        assertThat(razorpayXMapper.toAccountStatus("invalid")).isEqualTo(AccountStatus.INVALID);
        assertThat(razorpayXMapper.toAccountStatus("closed")).isEqualTo(AccountStatus.UNKNOWN);
        assertThat(razorpayXMapper.toAccountStatus(null)).isEqualTo(AccountStatus.UNKNOWN);
    }

    private static RazorpayXValidationResponse validationResponse(
            String status, RazorpayXValidationResults razorpayXValidationResults) {
        return new RazorpayXValidationResponse(
                "fav_1",
                status,
                razorpayXValidationResults,
                new RazorpayXFundAccountResponse("fa_1", "cont_1"),
                Map.of());
    }
}
