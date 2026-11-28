package com.proxycare.features.caretaker.dto.request;

import jakarta.validation.constraints.NotNull;
import java.time.ZonedDateTime;

/** C6 Reschedule call: the new video KYC call time (any future time, OQ-5). */
public record VkycBookingRequest(@NotNull ZonedDateTime vkycSlotAt) {}
