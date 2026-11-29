package com.proxycare.infrastructure.payout.razorpayx.gateway;

import static org.assertj.core.api.Assertions.assertThat;
import static org.junit.jupiter.api.Assertions.assertThrows;

import com.proxycare.common.exception.ErrorCode;
import com.proxycare.infrastructure.payout.exception.BankVerificationRejectedException;
import com.proxycare.infrastructure.payout.exception.WebhookSignatureInvalidException;
import com.proxycare.infrastructure.payout.model.AccountStatus;
import com.proxycare.infrastructure.payout.model.BankVerification;
import com.proxycare.infrastructure.payout.model.BankVerificationCommand;
import com.proxycare.infrastructure.payout.model.ValidationStatus;
import com.proxycare.infrastructure.payout.razorpayx.config.RazorpayXProperties;
import com.proxycare.infrastructure.payout.razorpayx.dto.request.RazorpayXValidationRequest;
import com.proxycare.infrastructure.payout.razorpayx.dto.response.RazorpayXValidationCollectionResponse;
import com.proxycare.infrastructure.payout.razorpayx.dto.response.RazorpayXValidationResponse;
import com.proxycare.infrastructure.payout.razorpayx.exception.RazorpayXException;
import com.proxycare.infrastructure.payout.razorpayx.mapper.RazorpayXMapperImpl;
import com.proxycare.support.FakeRazorpayXClient;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.time.Duration;
import java.util.Collections;
import java.util.HexFormat;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.json.JsonMapper;

class RazorpayXBankVerificationServiceTest {

    private static final String WEBHOOK_SECRET = "webhook-secret";
    private static final RazorpayXProperties RAZORPAYX_PROPERTIES = new RazorpayXProperties(
            "http://localhost:9", "key", "secret", "2323230000000000", WEBHOOK_SECRET, 70.0,
            Duration.ofSeconds(1), Duration.ofSeconds(1));
    private static final UUID VERIFICATION_REQUEST_ID = UUID.fromString("22222222-2222-2222-2222-222222222222");
    private static final BankVerificationCommand BANK_VERIFICATION_COMMAND = new BankVerificationCommand(
            VERIFICATION_REQUEST_ID, UUID.fromString("11111111-1111-1111-1111-111111111111"),
            "Anita Sharma", "50100123456789", "HDFC0001234");

    private final FakeRazorpayXClient fakeRazorpayXClient = new FakeRazorpayXClient();
    private final RazorpayXBankVerificationService razorpayXBankVerificationService =
            bankVerificationServiceWith(fakeRazorpayXClient);

    // ---- requestVerification ----

    @Test
    void requestVerificationReturnsTheNewIdsStillRunning() {
        BankVerification bankVerification = razorpayXBankVerificationService.requestVerification(BANK_VERIFICATION_COMMAND);

        assertThat(bankVerification.contactId()).isEqualTo("cont_11111111-1111-1111-1111-111111111111");
        assertThat(bankVerification.fundAccountId())
                .isEqualTo(fakeRazorpayXClient.razorpayXValidationRequests().getFirst().fundAccount().id());
        assertThat(bankVerification.validationId()).startsWith("fav_");
        assertThat(bankVerification.validationStatus()).isEqualTo(ValidationStatus.IN_PROGRESS);
    }

    @Test
    void requestVerificationSendsFromOurBusinessAccount() {
        razorpayXBankVerificationService.requestVerification(BANK_VERIFICATION_COMMAND);

        RazorpayXValidationRequest razorpayXValidationRequest =
                fakeRazorpayXClient.razorpayXValidationRequests().getFirst();
        assertThat(razorpayXValidationRequest.accountNumber()).isEqualTo("2323230000000000");
        assertThat(razorpayXValidationRequest.notes())
                .containsEntry("bank_verification_request_id", VERIFICATION_REQUEST_ID.toString());
    }

    @Test
    void aValidationAnsweredWithoutAnIdIsAnExternalServiceError() {
        FakeRazorpayXClient razorpayXClientWithoutIds = new FakeRazorpayXClient() {
            @Override
            public RazorpayXValidationResponse createValidation(RazorpayXValidationRequest razorpayXValidationRequest) {
                return new RazorpayXValidationResponse(null, "created", null, null, null);
            }
        };

        RazorpayXException razorpayXException = assertThrows(RazorpayXException.class,
                () -> bankVerificationServiceWith(razorpayXClientWithoutIds).requestVerification(BANK_VERIFICATION_COMMAND));

        assertThat(razorpayXException.getErrorCode()).isEqualTo(ErrorCode.EXTERNAL_SERVICE_ERROR);
    }

    @Test
    void aRequestRazorpayXRefusesIsARejectedBankVerification() {
        fakeRazorpayXClient.rejectRequests();

        BankVerificationRejectedException bankVerificationRejectedException = assertThrows(
                BankVerificationRejectedException.class,
                () -> razorpayXBankVerificationService.requestVerification(BANK_VERIFICATION_COMMAND));

        assertThat(bankVerificationRejectedException.getErrorCode()).isEqualTo(ErrorCode.EXTERNAL_SERVICE_ERROR);
        assertThat(fakeRazorpayXClient.razorpayXValidationRequests()).isEmpty();
    }

    // ---- findVerificationByRequestId ----

    @Test
    void noDepositForTheAttemptIsEmpty() {
        fakeRazorpayXClient.addUntaggedValidations(3);

        assertThat(razorpayXBankVerificationService.findVerificationByRequestId(VERIFICATION_REQUEST_ID)).isEmpty();
    }

    @Test
    void theDepositTaggedWithTheAttemptIsFound() {
        String validationId = fakeRazorpayXClient.addValidationTaggedWith(VERIFICATION_REQUEST_ID);
        fakeRazorpayXClient.addValidationTaggedWith(UUID.randomUUID());

        Optional<BankVerification> bankVerification =
                razorpayXBankVerificationService.findVerificationByRequestId(VERIFICATION_REQUEST_ID);

        assertThat(bankVerification).map(BankVerification::validationId).contains(validationId);
        assertThat(bankVerification).map(BankVerification::fundAccountId).contains("fa_earlier");
    }

    @Test
    void theDepositIsFoundOnALaterPage() {
        String validationId = fakeRazorpayXClient.addValidationTaggedWith(VERIFICATION_REQUEST_ID);
        fakeRazorpayXClient.addUntaggedValidations(250);

        assertThat(razorpayXBankVerificationService.findVerificationByRequestId(VERIFICATION_REQUEST_ID))
                .map(BankVerification::validationId)
                .contains(validationId);
    }

    // An empty answer could make the caller send a second Rs 1, so not knowing is an error.
    @Test
    void aListThatNeverEndsIsAnExternalServiceErrorNotEmpty() {
        FakeRazorpayXClient endlessRazorpayXClient = new FakeRazorpayXClient() {
            @Override
            public Optional<RazorpayXValidationCollectionResponse> listValidations(
                    String accountNumber, int count, int skip) {
                RazorpayXValidationResponse untagged = new RazorpayXValidationResponse("fav_x", "completed", null, null, null);
                return Optional.of(new RazorpayXValidationCollectionResponse(Collections.nCopies(count, untagged)));
            }
        };

        RazorpayXException razorpayXException = assertThrows(RazorpayXException.class,
                () -> bankVerificationServiceWith(endlessRazorpayXClient)
                        .findVerificationByRequestId(VERIFICATION_REQUEST_ID));

        assertThat(razorpayXException.getErrorCode()).isEqualTo(ErrorCode.EXTERNAL_SERVICE_ERROR);
    }

    @Test
    void anEmptyListAnswerIsNoDeposit() {
        FakeRazorpayXClient emptyRazorpayXClient = new FakeRazorpayXClient() {
            @Override
            public Optional<RazorpayXValidationCollectionResponse> listValidations(
                    String accountNumber, int count, int skip) {
                return Optional.empty();
            }
        };

        assertThat(bankVerificationServiceWith(emptyRazorpayXClient).findVerificationByRequestId(VERIFICATION_REQUEST_ID))
                .isEmpty();
    }

    // ---- fetchVerification ----

    // ---- maxAttemptDuration ----

    // Every call may wait the connect and the read timeout: 20 list pages for the lookup, then 3 calls to send.
    @Test
    void anAttemptTakesAtMostTheLookupAndTheSendAtTheirTimeouts() {
        assertThat(razorpayXBankVerificationService.maxAttemptDuration()).isEqualTo(Duration.ofSeconds(2 * 23));
    }

    @Test
    void fetchVerificationReturnsTheCurrentState() {
        String validationId = razorpayXBankVerificationService.requestVerification(BANK_VERIFICATION_COMMAND)
                .validationId();
        fakeRazorpayXClient.completeValidation(validationId, "active", "ANITA SHARMA", 88.0);

        BankVerification bankVerification = razorpayXBankVerificationService.fetchVerification(validationId);

        assertThat(bankVerification.validationStatus()).isEqualTo(ValidationStatus.COMPLETED);
        assertThat(bankVerification.accountStatus()).isEqualTo(AccountStatus.ACTIVE);
        assertThat(bankVerification.registeredName()).isEqualTo("ANITA SHARMA");
        assertThat(bankVerification.nameMatchScore()).isEqualTo(88.0);
    }

    // ---- parseWebhook ----

    @Test
    void aSignedValidationEventIsRead() throws Exception {
        byte[] rawBody = validationEvent().getBytes(StandardCharsets.UTF_8);

        Optional<BankVerification> bankVerification = razorpayXBankVerificationService.parseWebhook(rawBody, sign(rawBody));

        assertThat(bankVerification).isPresent();
        assertThat(bankVerification.get().validationId()).isEqualTo("fav_1");
        assertThat(bankVerification.get().validationStatus()).isEqualTo(ValidationStatus.COMPLETED);
        assertThat(bankVerification.get().accountStatus()).isEqualTo(AccountStatus.ACTIVE);
        assertThat(bankVerification.get().nameMatchScore()).isEqualTo(91.0);
        assertThat(bankVerification.get().contactId()).isEqualTo("cont_1");
    }

    @Test
    void theSignatureMayBeUpperCaseOrPadded() throws Exception {
        byte[] rawBody = validationEvent().getBytes(StandardCharsets.UTF_8);

        assertThat(razorpayXBankVerificationService.parseWebhook(rawBody, " " + sign(rawBody).toUpperCase() + " "))
                .isPresent();
    }

    @Test
    void aWrongSignatureIsRejected() throws Exception {
        byte[] rawBody = validationEvent().getBytes(StandardCharsets.UTF_8);
        byte[] otherBody = "{}".getBytes(StandardCharsets.UTF_8);

        assertThrows(WebhookSignatureInvalidException.class,
                () -> razorpayXBankVerificationService.parseWebhook(rawBody, sign(otherBody)));
    }

    @Test
    void aMissingOrBlankSignatureIsRejected() {
        byte[] rawBody = validationEvent().getBytes(StandardCharsets.UTF_8);

        assertThrows(WebhookSignatureInvalidException.class,
                () -> razorpayXBankVerificationService.parseWebhook(rawBody, null));
        assertThrows(WebhookSignatureInvalidException.class,
                () -> razorpayXBankVerificationService.parseWebhook(rawBody, "  "));
    }

    @Test
    void anEventWithoutAValidationIsEmpty() throws Exception {
        for (String body : List.of(
                "{\"event\": \"payout.processed\", \"payload\": {\"payout\": {\"entity\": {\"id\": \"pout_1\"}}}}",
                "{\"event\": \"fund_account.validation.completed\"}",
                "{\"event\": \"fund_account.validation.completed\", \"payload\": {\"fund_account.validation\": {}}}")) {
            byte[] rawBody = body.getBytes(StandardCharsets.UTF_8);

            assertThat(razorpayXBankVerificationService.parseWebhook(rawBody, sign(rawBody))).isEmpty();
        }
    }

    @Test
    void aSignedBodyThatIsNotJsonIsAnExternalServiceError() throws Exception {
        byte[] rawBody = "not json".getBytes(StandardCharsets.UTF_8);

        RazorpayXException razorpayXException = assertThrows(RazorpayXException.class,
                () -> razorpayXBankVerificationService.parseWebhook(rawBody, sign(rawBody)));

        assertThat(razorpayXException.getErrorCode()).isEqualTo(ErrorCode.EXTERNAL_SERVICE_ERROR);
        assertThat(razorpayXException.getCause()).isNull();
    }

    private static RazorpayXBankVerificationService bankVerificationServiceWith(RazorpayXClient razorpayXClient) {
        return new RazorpayXBankVerificationService(
                razorpayXClient, RAZORPAYX_PROPERTIES, new RazorpayXMapperImpl(), JsonMapper.builder().build());
    }

    private static String validationEvent() {
        return """
                {"event": "fund_account.validation.completed",
                 "payload": {"fund_account.validation": {"entity": {
                     "id": "fav_1", "status": "completed",
                     "results": {"account_status": "active", "registered_name": "ANITA SHARMA", "name_match_score": 91},
                     "fund_account": {"id": "fa_1", "contact_id": "cont_1"},
                     "notes": {"bank_verification_request_id": "22222222-2222-2222-2222-222222222222"}}}}}
                """;
    }

    private static String sign(byte[] rawBody) throws GeneralSecurityException {
        Mac mac = Mac.getInstance("HmacSHA256");
        mac.init(new SecretKeySpec(WEBHOOK_SECRET.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
        return HexFormat.of().formatHex(mac.doFinal(rawBody));
    }
}
