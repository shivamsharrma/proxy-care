package com.proxycare.common.api;

import java.time.ZonedDateTime;

public record ResponseMeta(
    String traceId,
    ZonedDateTime timestamp
) {}
