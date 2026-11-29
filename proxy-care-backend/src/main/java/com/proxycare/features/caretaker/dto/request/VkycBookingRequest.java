package com.proxycare.features.caretaker.dto.request;

import jakarta.validation.constraints.Future;
import jakarta.validation.constraints.NotNull;
import java.time.ZonedDateTime;

/** C6 Reschedule call: the new video KYC call time (any future time, OQ-5). */
public record VkycBookingRequest(
        @NotNull @Future(message = VkycBookingRequest.VKYC_SLOT_IN_PAST_MESSAGE) ZonedDateTime vkycSlotAt
) {

    // "Future" is read from the app's Clock (config/validation/ValidationClockConfig).
    static final String VKYC_SLOT_IN_PAST_MESSAGE = "must be in the future";
}
