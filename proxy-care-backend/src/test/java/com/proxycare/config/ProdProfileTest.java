package com.proxycare.config;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.proxycare.ProxyCareApplication;
import com.proxycare.support.IntegrationTest;
import java.io.PrintWriter;
import java.io.StringWriter;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.util.ArrayList;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.builder.SpringApplicationBuilder;
import org.springframework.boot.context.TypeExcludeFilter;
import org.springframework.boot.context.properties.bind.validation.BindValidationException;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.web.server.context.WebServerApplicationContext;
import org.springframework.context.ConfigurableApplicationContext;
import org.springframework.core.type.classreading.MetadataReader;
import org.springframework.core.type.classreading.MetadataReaderFactory;
import org.testcontainers.postgresql.PostgreSQLContainer;

/**
 * Starts the real application with the prod profile (prod config, no test overrides) against the shared
 * test database, the way it starts in production.
 */
class ProdProfileTest extends IntegrationTest {

    @Autowired
    PostgreSQLContainer postgreSQLContainer;

    private static final String SUPABASE_URL = "--SUPABASE_URL=https://test.supabase.co";
    // Clearly fake: base64 of "test-only-bank-account-key-32b!!".
    private static final String BANK_ACCOUNT_ENCRYPTION_KEY =
            "--BANK_ACCOUNT_ENCRYPTION_KEY=dGVzdC1vbmx5LWJhbmstYWNjb3VudC1rZXktMzJiISE=";
    // The bank verification (RazorpayX) settings the app needs to start; all clearly fake.
    private static final List<String> RAZORPAYX_SETTINGS = List.of(
            "--RAZORPAY_KEY_ID=rzp_test_fake",
            "--RAZORPAY_KEY_SECRET=test-key-secret",
            "--RAZORPAYX_ACCOUNT_NUMBER=0000000000000000",
            "--RAZORPAYX_WEBHOOK_SECRET=test-razorpayx-webhook-secret",
            "--RAZORPAYX_NAME_MATCH_THRESHOLD=70");

    @Test
    void swaggerAndApiDocsAreDisabled() throws Exception {
        try (ConfigurableApplicationContext app = start(List.of(SUPABASE_URL))) {
            assertThat(get(app, "/v3/api-docs")).isEqualTo(404);
            assertThat(get(app, "/swagger-ui/index.html")).isEqualTo(404);
        }
    }

    @Test
    void startupFailsWithoutSupabaseUrl() {
        assertThatThrownBy(() -> start(List.of()).close())
                .hasRootCauseInstanceOf(BindValidationException.class)
                .rootCause()
                .hasMessageContaining("proxycare.security.jwt")
                .hasMessageContaining("supabaseUrl");
    }

    /** Google, Uber and the Razorpay payment webhook stay optional until their features are built. */
    @Test
    void startupSucceedsWithOnlyTheRequiredSettings() {
        try (ConfigurableApplicationContext app = start(List.of(SUPABASE_URL))) {
            assertThat(app.isRunning()).isTrue();
        }
    }

    @Test
    void startupFailsWithoutTheBankAccountEncryptionKey() {
        assertThatThrownBy(() -> startWithout(BANK_ACCOUNT_ENCRYPTION_KEY).close())
                .hasStackTraceContaining("bankAccountEncryptionKey");
    }

    @Test
    void startupFailsWithABankAccountEncryptionKeyOfTheWrongLength() {
        // Clearly fake: base64 of "only-16-bytes-ok", a 16-byte key.
        String wrongLengthKey = "b25seS0xNi1ieXRlcy1vaw==";

        assertThatThrownBy(() -> start(List.of(SUPABASE_URL, "--BANK_ACCOUNT_ENCRYPTION_KEY=" + wrongLengthKey),
                        BANK_ACCOUNT_ENCRYPTION_KEY).close())
                .hasStackTraceContaining("must be the base64 of a 32-byte key")
                .satisfies(throwable -> assertThat(stackTraceOf(throwable)).doesNotContain(wrongLengthKey));
    }

    @Test
    void startupFailsWithoutTheRazorpayKeyId() {
        assertThatThrownBy(() -> startWithout("--RAZORPAY_KEY_ID=rzp_test_fake").close())
                .hasStackTraceContaining("proxycare.razorpayx")
                .hasStackTraceContaining("keyId");
    }

    @Test
    void startupFailsWithoutTheRazorpayKeySecret() {
        assertThatThrownBy(() -> startWithout("--RAZORPAY_KEY_SECRET=test-key-secret").close())
                .hasStackTraceContaining("proxycare.razorpayx")
                .hasStackTraceContaining("keySecret");
    }

    @Test
    void startupFailsWithoutTheRazorpayXAccountNumber() {
        assertThatThrownBy(() -> startWithout("--RAZORPAYX_ACCOUNT_NUMBER=0000000000000000").close())
                .hasStackTraceContaining("proxycare.razorpayx")
                .hasStackTraceContaining("accountNumber");
    }

    @Test
    void startupFailsWithoutTheRazorpayXWebhookSecret() {
        assertThatThrownBy(() -> startWithout("--RAZORPAYX_WEBHOOK_SECRET=test-razorpayx-webhook-secret").close())
                .hasStackTraceContaining("proxycare.razorpayx")
                .hasStackTraceContaining("webhookSecret");
    }

    @Test
    void startupFailsWithoutTheNameMatchThreshold() {
        assertThatThrownBy(() -> startWithout("--RAZORPAYX_NAME_MATCH_THRESHOLD=70").close())
                .hasStackTraceContaining("RAZORPAYX_NAME_MATCH_THRESHOLD");
    }

    // A claim reserves an attempt for one poll interval; a shorter one could let a second run send another Rs 1.
    @Test
    void startupFailsWithAPollIntervalShorterThanOneAttemptsVendorCalls() {
        assertThatThrownBy(() -> start(List.of(SUPABASE_URL, "--proxycare.bank-verification.poll-interval=1m")).close())
                .hasStackTraceContaining("proxycare.bank-verification.poll-interval");
    }

    /** Starts with the Supabase URL and every required setting except {@code missingSetting}. */
    private ConfigurableApplicationContext startWithout(String missingSetting) {
        return start(List.of(SUPABASE_URL), missingSetting);
    }

    private ConfigurableApplicationContext start(List<String> extraArgs) {
        return start(extraArgs, null);
    }

    private ConfigurableApplicationContext start(List<String> extraArgs, String missingSetting) {
        List<String> args = new ArrayList<>(List.of(
                "--DB_URL=" + postgreSQLContainer.getJdbcUrl(),
                "--DB_USER=" + postgreSQLContainer.getUsername(),
                "--DB_PASSWORD=" + postgreSQLContainer.getPassword(),
                // The shared DB also holds test migrations; let Flyway resolve them.
                "--spring.flyway.locations=classpath:db/migration,classpath:db/testmigration",
                "--server.port=0"));
        args.add(BANK_ACCOUNT_ENCRYPTION_KEY);
        args.addAll(RAZORPAYX_SETTINGS);
        args.remove(missingSetting);
        args.addAll(extraArgs);
        return new SpringApplicationBuilder(ProxyCareApplication.class)
                .profiles("prod")
                // Component scanning would otherwise pick up @TestConfiguration classes from the test classpath.
                .initializers(ctx -> ctx.getBeanFactory().registerSingleton("excludeTestConfig", new ExcludeTestConfig()))
                .run(args.toArray(String[]::new));
    }

    private static String stackTraceOf(Throwable throwable) {
        StringWriter stringWriter = new StringWriter();
        throwable.printStackTrace(new PrintWriter(stringWriter));
        return stringWriter.toString();
    }

    private static int get(ConfigurableApplicationContext app, String path) throws Exception {
        int port = ((WebServerApplicationContext) app).getWebServer().getPort();
        try (HttpClient http = HttpClient.newHttpClient()) {
            HttpRequest request = HttpRequest.newBuilder(URI.create("http://localhost:" + port + path)).build();
            return http.send(request, HttpResponse.BodyHandlers.discarding()).statusCode();
        }
    }

    static class ExcludeTestConfig extends TypeExcludeFilter {
        @Override
        public boolean match(MetadataReader reader, MetadataReaderFactory factory) {
            return reader.getAnnotationMetadata().isAnnotated(TestConfiguration.class.getName());
        }
    }
}
