package com.proxycare.config.validation;

import java.time.Clock;
import org.springframework.boot.validation.autoconfigure.ValidationConfigurationCustomizer;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/**
 * Bean Validation's {@code @Future} / {@code @Past} read "now" from the app's Clock, not the system clock, so request
 * rules and services agree on the time (and tests move it with MutableClock).
 */
@Configuration(proxyBeanMethods = false)
public class ValidationClockConfig {

    @Bean
    ValidationConfigurationCustomizer clockProviderCustomizer(Clock clock) {
        return configuration -> configuration.clockProvider(() -> clock);
    }
}
