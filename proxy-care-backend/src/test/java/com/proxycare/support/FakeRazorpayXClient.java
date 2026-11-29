package com.proxycare.support;

import com.proxycare.common.exception.ErrorCode;
import com.proxycare.infrastructure.payout.razorpayx.dto.request.RazorpayXContactRequest;
import com.proxycare.infrastructure.payout.razorpayx.dto.request.RazorpayXFundAccountRequest;
import com.proxycare.infrastructure.payout.razorpayx.dto.request.RazorpayXValidationRequest;
import com.proxycare.infrastructure.payout.razorpayx.dto.response.RazorpayXContactResponse;
import com.proxycare.infrastructure.payout.razorpayx.dto.response.RazorpayXFundAccountResponse;
import com.proxycare.infrastructure.payout.razorpayx.dto.response.RazorpayXValidationCollectionResponse;
import com.proxycare.infrastructure.payout.razorpayx.dto.response.RazorpayXValidationResponse;
import com.proxycare.infrastructure.payout.razorpayx.dto.response.RazorpayXValidationResults;
import com.proxycare.infrastructure.payout.razorpayx.exception.RazorpayXException;
import com.proxycare.infrastructure.payout.razorpayx.exception.RazorpayXRequestRejectedException;
import com.proxycare.infrastructure.payout.razorpayx.gateway.RazorpayXClient;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

/**
 * RazorpayX in tests, in memory: it keeps what was sent and the validations it holds, newest first like the list
 * endpoint. A new validation starts as {@code created}; a test then completes or fails it. {@link #failWith} makes
 * every call throw like an unreachable or failing vendor; {@link #rejectRequests} makes the create calls throw what
 * RazorpayXConfig throws for a 4xx answer.
 */
public class FakeRazorpayXClient implements RazorpayXClient {

    public static final String STATUS_CREATED = "created";
    public static final String STATUS_COMPLETED = "completed";
    public static final String STATUS_FAILED = "failed";
    public static final String ACCOUNT_STATUS_ACTIVE = "active";
    public static final String ACCOUNT_STATUS_INVALID = "invalid";
    private static final String REQUEST_ID_NOTE = "bank_verification_request_id";

    private final List<RazorpayXContactRequest> razorpayXContactRequests = new ArrayList<>();
    private final List<RazorpayXFundAccountRequest> razorpayXFundAccountRequests = new ArrayList<>();
    private final List<RazorpayXValidationRequest> razorpayXValidationRequests = new ArrayList<>();
    private final Map<String, String> contactIdsByFundAccountId = new HashMap<>();
    private final Map<String, RazorpayXValidationResponse> razorpayXValidationResponses = new LinkedHashMap<>();
    private ErrorCode failureErrorCode;
    private boolean rejectingRequests;
    private int listValidationsCalls;
    private int sequence;

    @Override
    public synchronized RazorpayXContactResponse createContact(RazorpayXContactRequest razorpayXContactRequest) {
        throwIfFailing();
        throwIfRejecting();
        razorpayXContactRequests.add(razorpayXContactRequest);
        return new RazorpayXContactResponse("cont_" + razorpayXContactRequest.referenceId());
    }

    @Override
    public synchronized RazorpayXFundAccountResponse createFundAccount(
            RazorpayXFundAccountRequest razorpayXFundAccountRequest) {
        throwIfFailing();
        throwIfRejecting();
        razorpayXFundAccountRequests.add(razorpayXFundAccountRequest);
        String fundAccountId = "fa_" + nextSequence();
        contactIdsByFundAccountId.put(fundAccountId, razorpayXFundAccountRequest.contactId());
        return new RazorpayXFundAccountResponse(fundAccountId, razorpayXFundAccountRequest.contactId());
    }

    @Override
    public synchronized RazorpayXValidationResponse createValidation(
            RazorpayXValidationRequest razorpayXValidationRequest) {
        throwIfFailing();
        throwIfRejecting();
        razorpayXValidationRequests.add(razorpayXValidationRequest);
        String fundAccountId = razorpayXValidationRequest.fundAccount().id();
        RazorpayXValidationResponse razorpayXValidationResponse = new RazorpayXValidationResponse(
                "fav_" + nextSequence(),
                STATUS_CREATED,
                null,
                new RazorpayXFundAccountResponse(fundAccountId, contactIdsByFundAccountId.get(fundAccountId)),
                razorpayXValidationRequest.notes());
        razorpayXValidationResponses.put(razorpayXValidationResponse.id(), razorpayXValidationResponse);
        return razorpayXValidationResponse;
    }

    @Override
    public synchronized RazorpayXValidationResponse fetchValidation(String validationId) {
        throwIfFailing();
        RazorpayXValidationResponse razorpayXValidationResponse = razorpayXValidationResponses.get(validationId);
        if (razorpayXValidationResponse == null) {
            throw new RazorpayXException(ErrorCode.EXTERNAL_SERVICE_ERROR);
        }
        return razorpayXValidationResponse;
    }

    @Override
    public synchronized Optional<RazorpayXValidationCollectionResponse> listValidations(
            String accountNumber, int count, int skip) {
        throwIfFailing();
        listValidationsCalls++;
        List<RazorpayXValidationResponse> newestFirst = new ArrayList<>(razorpayXValidationResponses.values()).reversed();
        List<RazorpayXValidationResponse> page = newestFirst.stream().skip(skip).limit(count).toList();
        return Optional.of(new RazorpayXValidationCollectionResponse(page));
    }

    /** A validation already at RazorpayX for an attempt, as if an earlier run sent it and died before committing. */
    public synchronized String addValidationTaggedWith(UUID verificationRequestId) {
        String validationId = "fav_" + nextSequence();
        razorpayXValidationResponses.put(validationId, new RazorpayXValidationResponse(
                validationId,
                STATUS_CREATED,
                null,
                new RazorpayXFundAccountResponse("fa_earlier", "cont_earlier"),
                Map.of(REQUEST_ID_NOTE, verificationRequestId.toString())));
        return validationId;
    }

    /** Validations with no notes, sent for something else, so a lookup has to page past them. */
    public synchronized void addUntaggedValidations(int count) {
        for (int index = 0; index < count; index++) {
            String validationId = "fav_" + nextSequence();
            razorpayXValidationResponses.put(validationId, new RazorpayXValidationResponse(
                    validationId, STATUS_COMPLETED, null, null, List.of()));
        }
    }

    public synchronized void completeValidation(
            String validationId, String accountStatus, String registeredName, Double nameMatchScore) {
        updateValidation(validationId, STATUS_COMPLETED,
                new RazorpayXValidationResults(accountStatus, registeredName, nameMatchScore));
    }

    public synchronized void failValidation(String validationId) {
        updateValidation(validationId, STATUS_FAILED, null);
    }

    public synchronized void failWith(ErrorCode errorCode) {
        failureErrorCode = errorCode;
    }

    public synchronized void rejectRequests() {
        rejectingRequests = true;
    }

    /** How often the validations were listed, i.e. looked through for a deposit an earlier run sent. */
    public synchronized int listValidationsCalls() {
        return listValidationsCalls;
    }

    public synchronized List<RazorpayXContactRequest> razorpayXContactRequests() {
        return List.copyOf(razorpayXContactRequests);
    }

    public synchronized List<RazorpayXFundAccountRequest> razorpayXFundAccountRequests() {
        return List.copyOf(razorpayXFundAccountRequests);
    }

    public synchronized List<RazorpayXValidationRequest> razorpayXValidationRequests() {
        return List.copyOf(razorpayXValidationRequests);
    }

    public synchronized void reset() {
        razorpayXContactRequests.clear();
        razorpayXFundAccountRequests.clear();
        razorpayXValidationRequests.clear();
        contactIdsByFundAccountId.clear();
        razorpayXValidationResponses.clear();
        failureErrorCode = null;
        rejectingRequests = false;
        listValidationsCalls = 0;
        sequence = 0;
    }

    private void updateValidation(String validationId, String status, RazorpayXValidationResults results) {
        RazorpayXValidationResponse razorpayXValidationResponse = razorpayXValidationResponses.get(validationId);
        razorpayXValidationResponses.put(validationId, new RazorpayXValidationResponse(
                validationId,
                status,
                results,
                razorpayXValidationResponse.fundAccount(),
                razorpayXValidationResponse.notes()));
    }

    private int nextSequence() {
        sequence++;
        return sequence;
    }

    private void throwIfRejecting() {
        if (rejectingRequests) {
            throw new RazorpayXRequestRejectedException(null);
        }
    }

    private void throwIfFailing() {
        if (failureErrorCode != null) {
            throw new RazorpayXException(failureErrorCode);
        }
    }
}
