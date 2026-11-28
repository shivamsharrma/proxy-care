package com.proxycare.common.validation;

/**
 * The mobile rule shared by every form that asks for a phone number: an E.164 string, India only in the MVP
 * ({@code +91} then 10 digits starting with 6, 7, 8 or 9), e.g. {@code +919876543210}.
 */
public final class IndianMobile {

    public static final String E164_PATTERN = "^\\+91[6-9]\\d{9}$";
    public static final String E164_MESSAGE = "must be +91 followed by 10 digits starting with 6, 7, 8 or 9";

    private IndianMobile() {}
}
