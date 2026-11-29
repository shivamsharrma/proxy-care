package com.proxycare.features.caretaker.config;

import com.proxycare.infrastructure.payout.gateway.IBankVerificationService;
import jakarta.annotation.PostConstruct;
import java.time.Duration;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

/**
 * Fails startup unless {@code proxycare.bank-verification.poll-interval} outlasts one attempt's vendor calls. A
 * claim reserves an attempt for one poll interval; one that runs out mid-call lets another run send a second Rs 1.
 */
@Component
@RequiredArgsConstructor
public class BankVerificationPollIntervalCheck {

    private final BankVerificationJobProperties bankVerificationJobProperties;
    private final IBankVerificationService bankVerificationService;

    @PostConstruct
    void requirePollIntervalLongerThanOneAttempt() {
        Duration pollInterval = bankVerificationJobProperties.pollInterval();
        Duration maxAttemptDuration = bankVerificationService.maxAttemptDuration();
        if (pollInterval.compareTo(maxAttemptDuration) <= 0) {
            throw new IllegalStateException("proxycare.bank-verification.poll-interval (" + pollInterval
                    + ") must be longer than one attempt's vendor calls can take (" + maxAttemptDuration + ")");
        }
    }
}
