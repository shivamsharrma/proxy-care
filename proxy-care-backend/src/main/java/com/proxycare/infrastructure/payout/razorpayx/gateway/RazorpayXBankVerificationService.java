package com.proxycare.infrastructure.payout.razorpayx.gateway;

import com.proxycare.common.exception.ErrorCode;
import com.proxycare.infrastructure.payout.exception.BankVerificationRejectedException;
import com.proxycare.infrastructure.payout.exception.WebhookSignatureInvalidException;
import com.proxycare.infrastructure.payout.gateway.IBankVerificationService;
import com.proxycare.infrastructure.payout.model.BankVerification;
import com.proxycare.infrastructure.payout.model.BankVerificationCommand;
import com.proxycare.infrastructure.payout.razorpayx.config.RazorpayXProperties;
import com.proxycare.infrastructure.payout.razorpayx.dto.response.RazorpayXContactResponse;
import com.proxycare.infrastructure.payout.razorpayx.dto.response.RazorpayXFundAccountResponse;
import com.proxycare.infrastructure.payout.razorpayx.dto.response.RazorpayXValidationCollectionResponse;
import com.proxycare.infrastructure.payout.razorpayx.dto.response.RazorpayXValidationResponse;
import com.proxycare.infrastructure.payout.razorpayx.dto.response.RazorpayXWebhookEvent;
import com.proxycare.infrastructure.payout.razorpayx.dto.response.RazorpayXWebhookPayloadEntry;
import com.proxycare.infrastructure.payout.razorpayx.exception.RazorpayXException;
import com.proxycare.infrastructure.payout.razorpayx.exception.RazorpayXRequestRejectedException;
import com.proxycare.infrastructure.payout.razorpayx.mapper.RazorpayXMapper;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.MessageDigest;
import java.time.Duration;
import java.util.HexFormat;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import org.springframework.stereotype.Component;
import tools.jackson.core.JacksonException;
import tools.jackson.databind.json.JsonMapper;

/**
 * A RazorpayX validation has no idempotency key, so each one carries our attempt id in
 * {@code notes.bank_verification_request_id}, and {@link #findVerificationByRequestId} finds it again by listing.
 * Contacts and fund accounts are deduplicated by RazorpayX itself (same fields return the existing one).
 */
@Component
public class RazorpayXBankVerificationService implements IBankVerificationService {

    private static final int VALIDATIONS_PAGE_SIZE = 100;
    // A bound on the reconciliation scan, so a vendor that ignores skip can't loop forever, and so the scan fits in
    // one claim on the attempt (maxAttemptDuration). An attempt beyond it is retried, never sent again.
    private static final int MAX_VALIDATION_PAGES = 20;
    // Contact, fund account, validation.
    private static final int CALLS_PER_TEST_DEPOSIT = 3;
    private static final String VALIDATION_PAYLOAD_KEY = "fund_account.validation";
    private static final String HMAC_ALGORITHM = "HmacSHA256";

    private final RazorpayXClient razorpayXClient;
    private final RazorpayXProperties razorpayXProperties;
    private final RazorpayXMapper razorpayXMapper;
    private final JsonMapper jsonMapper;

    public RazorpayXBankVerificationService(
            RazorpayXClient razorpayXClient,
            RazorpayXProperties razorpayXProperties,
            RazorpayXMapper razorpayXMapper,
            JsonMapper jsonMapper) {
        this.razorpayXClient = razorpayXClient;
        this.razorpayXProperties = razorpayXProperties;
        this.razorpayXMapper = razorpayXMapper;
        this.jsonMapper = jsonMapper;
    }

    @Override
    public BankVerification requestVerification(BankVerificationCommand bankVerificationCommand) {
        try {
            return sendTestDeposit(bankVerificationCommand);
        } catch (RazorpayXRequestRejectedException razorpayXRequestRejectedException) {
            throw new BankVerificationRejectedException(razorpayXRequestRejectedException);
        }
    }

    private BankVerification sendTestDeposit(BankVerificationCommand bankVerificationCommand) {
        RazorpayXContactResponse razorpayXContactResponse = razorpayXClient.createContact(
                razorpayXMapper.toRazorpayXContactRequest(bankVerificationCommand.caretakerId()));
        RazorpayXFundAccountResponse razorpayXFundAccountResponse = razorpayXClient.createFundAccount(
                razorpayXMapper.toRazorpayXFundAccountRequest(razorpayXContactResponse.id(), bankVerificationCommand));
        RazorpayXValidationResponse razorpayXValidationResponse = razorpayXClient.createValidation(
                razorpayXMapper.toRazorpayXValidationRequest(
                        razorpayXProperties.accountNumber(),
                        razorpayXFundAccountResponse.id(),
                        bankVerificationCommand.verificationRequestId()));
        if (razorpayXValidationResponse.id() == null) {
            throw new RazorpayXException(ErrorCode.EXTERNAL_SERVICE_ERROR);
        }

        return razorpayXMapper.toBankVerification(
                razorpayXContactResponse.id(), razorpayXFundAccountResponse.id(), razorpayXValidationResponse);
    }

    @Override
    public Optional<BankVerification> findVerificationByRequestId(UUID verificationRequestId) {
        for (int page = 0; page < MAX_VALIDATION_PAGES; page++) {
            List<RazorpayXValidationResponse> razorpayXValidationResponses = razorpayXClient.listValidations(
                            razorpayXProperties.accountNumber(), VALIDATIONS_PAGE_SIZE, page * VALIDATIONS_PAGE_SIZE)
                    .map(RazorpayXValidationCollectionResponse::items)
                    .orElseGet(List::of);
            Optional<RazorpayXValidationResponse> matchingValidationResponse = razorpayXValidationResponses.stream()
                    .filter(razorpayXValidationResponse ->
                            isTaggedWith(razorpayXValidationResponse, verificationRequestId))
                    .findFirst();
            if (matchingValidationResponse.isPresent()) {
                return matchingValidationResponse.map(razorpayXMapper::toBankVerification);
            }
            if (razorpayXValidationResponses.size() < VALIDATIONS_PAGE_SIZE) {
                return Optional.empty();
            }
        }
        // Not knowing is not "not found": an empty answer here could send a second Rs 1.
        throw new RazorpayXException(ErrorCode.EXTERNAL_SERVICE_ERROR);
    }

    @Override
    public Duration maxAttemptDuration() {
        Duration maxCallDuration = razorpayXProperties.connectTimeout().plus(razorpayXProperties.readTimeout());
        return maxCallDuration.multipliedBy(MAX_VALIDATION_PAGES + CALLS_PER_TEST_DEPOSIT);
    }

    @Override
    public BankVerification fetchVerification(String validationId) {
        RazorpayXValidationResponse razorpayXValidationResponse = razorpayXClient.fetchValidation(validationId);
        return razorpayXMapper.toBankVerification(razorpayXValidationResponse);
    }

    @Override
    public Optional<BankVerification> parseWebhook(byte[] rawBody, String signature) {
        if (!hasValidSignature(rawBody, signature)) {
            throw new WebhookSignatureInvalidException();
        }

        RazorpayXWebhookEvent razorpayXWebhookEvent = readWebhookEvent(rawBody);
        Map<String, RazorpayXWebhookPayloadEntry> payload = razorpayXWebhookEvent.payload();
        RazorpayXWebhookPayloadEntry validationPayloadEntry = payload == null ? null : payload.get(VALIDATION_PAYLOAD_KEY);
        if (validationPayloadEntry == null || validationPayloadEntry.entity() == null) {
            return Optional.empty();
        }
        return Optional.of(razorpayXMapper.toBankVerification(validationPayloadEntry.entity()));
    }

    // The cause is dropped on purpose: Jackson's message quotes the body, which holds the registered name.
    private RazorpayXWebhookEvent readWebhookEvent(byte[] rawBody) {
        try {
            return jsonMapper.readValue(rawBody, RazorpayXWebhookEvent.class);
        } catch (JacksonException jacksonException) {
            throw new RazorpayXException(ErrorCode.EXTERNAL_SERVICE_ERROR);
        }
    }

    // RazorpayX signs the raw body: hex HMAC-SHA256 with the webhook secret. Compared in constant time.
    private boolean hasValidSignature(byte[] rawBody, String signature) {
        if (signature == null || signature.isBlank()) {
            return false;
        }
        byte[] expectedSignature = HexFormat.of().formatHex(hmacSha256(rawBody)).getBytes(StandardCharsets.US_ASCII);
        byte[] receivedSignature = signature.trim().toLowerCase(Locale.ROOT).getBytes(StandardCharsets.US_ASCII);
        return MessageDigest.isEqual(expectedSignature, receivedSignature);
    }

    private byte[] hmacSha256(byte[] rawBody) {
        try {
            Mac mac = Mac.getInstance(HMAC_ALGORITHM);
            mac.init(new SecretKeySpec(
                    razorpayXProperties.webhookSecret().getBytes(StandardCharsets.UTF_8), HMAC_ALGORITHM));
            return mac.doFinal(rawBody);
        } catch (GeneralSecurityException generalSecurityException) {
            throw new IllegalStateException(HMAC_ALGORITHM + " is not available", generalSecurityException);
        }
    }

    private static boolean isTaggedWith(RazorpayXValidationResponse razorpayXValidationResponse, UUID verificationRequestId) {
        return razorpayXValidationResponse.notes() instanceof Map<?, ?> notes
                && verificationRequestId.toString().equals(notes.get(RazorpayXMapper.REQUEST_ID_NOTE));
    }
}
