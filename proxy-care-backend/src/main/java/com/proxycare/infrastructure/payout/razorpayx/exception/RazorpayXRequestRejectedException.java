package com.proxycare.infrastructure.payout.razorpayx.exception;

import com.proxycare.common.exception.ErrorCode;

/**
 * RazorpayX answered a request with a 4xx that sending it again won't change (e.g. 400 BAD_REQUEST_ERROR for a bank
 * account it refuses). Rate limiting (429) and request timeouts (408) stay a plain, retryable RazorpayXException.
 */
public class RazorpayXRequestRejectedException extends RazorpayXException {

    public RazorpayXRequestRejectedException(Throwable cause) {
        super(ErrorCode.EXTERNAL_SERVICE_ERROR, cause);
    }
}
