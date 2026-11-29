package com.proxycare.infrastructure.payout.razorpayx.config;

import static org.assertj.core.api.Assertions.assertThat;
import static org.junit.jupiter.api.Assertions.assertThrows;

import com.proxycare.common.exception.ErrorCode;
import com.proxycare.infrastructure.payout.razorpayx.dto.request.RazorpayXBankAccountRequest;
import com.proxycare.infrastructure.payout.razorpayx.dto.request.RazorpayXFundAccountReference;
import com.proxycare.infrastructure.payout.razorpayx.dto.request.RazorpayXFundAccountRequest;
import com.proxycare.infrastructure.payout.razorpayx.dto.request.RazorpayXValidationRequest;
import com.proxycare.infrastructure.payout.razorpayx.dto.response.RazorpayXValidationResponse;
import com.proxycare.infrastructure.payout.razorpayx.exception.RazorpayXException;
import com.proxycare.infrastructure.payout.razorpayx.exception.RazorpayXRequestRejectedException;
import com.proxycare.infrastructure.payout.razorpayx.gateway.RazorpayXClient;
import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpServer;
import java.io.IOException;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.Map;
import java.util.concurrent.atomic.AtomicReference;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

/** The RazorpayXClient built by RazorpayXConfig, against a local HttpServer standing in for api.razorpay.com. */
class RazorpayXClientTest {

    private HttpServer httpServer;
    private RazorpayXClient razorpayXClient;
    private final AtomicReference<String> receivedRequestBody = new AtomicReference<>();
    private final AtomicReference<String> receivedAuthorization = new AtomicReference<>();
    private final AtomicReference<String> receivedQuery = new AtomicReference<>();

    @BeforeEach
    void startHttpServer() throws IOException {
        httpServer = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
        httpServer.start();
        razorpayXClient = razorpayXClientAt("http://127.0.0.1:" + httpServer.getAddress().getPort());
    }

    @AfterEach
    void stopHttpServer() {
        httpServer.stop(0);
    }

    @Test
    void aFundAccountIsPostedAsSnakeCaseJsonWithBasicAuth() {
        answer("/v1/fund_accounts", 200, "{\"id\": \"fa_1\", \"contact_id\": \"cont_1\"}");

        String fundAccountId = razorpayXClient.createFundAccount(new RazorpayXFundAccountRequest(
                        "cont_1", "bank_account",
                        new RazorpayXBankAccountRequest("Anita Sharma", "HDFC0001234", "50100123456789")))
                .id();

        assertThat(fundAccountId).isEqualTo("fa_1");
        assertThat(receivedAuthorization.get()).isEqualTo("Basic a2V5OnNlY3JldA==");
        assertThat(receivedRequestBody.get())
                .contains("\"contact_id\":\"cont_1\"")
                .contains("\"account_type\":\"bank_account\"")
                .contains("\"account_number\":\"50100123456789\"");
    }

    @Test
    void aValidationIsReadIncludingItsNestedResults() {
        answer("/v1/fund_accounts/validations", 200, """
                {"id": "fav_1", "status": "completed",
                 "results": {"account_status": "active", "registered_name": "ANITA SHARMA", "name_match_score": 90},
                 "fund_account": {"id": "fa_1", "contact_id": "cont_1"}, "notes": []}
                """);

        RazorpayXValidationResponse razorpayXValidationResponse = razorpayXClient.createValidation(
                new RazorpayXValidationRequest("acc", new RazorpayXFundAccountReference("fa_1"), 100L, "INR",
                        Map.of("bank_verification_request_id", "attempt-1")));

        assertThat(razorpayXValidationResponse.results().accountStatus()).isEqualTo("active");
        assertThat(razorpayXValidationResponse.results().nameMatchScore()).isEqualTo(90.0);
        assertThat(razorpayXValidationResponse.fundAccount().contactId()).isEqualTo("cont_1");
        assertThat(receivedRequestBody.get())
                .contains("\"fund_account\":{\"id\":\"fa_1\"}")
                .contains("\"amount\":100")
                .contains("\"notes\":{\"bank_verification_request_id\":\"attempt-1\"}");
    }

    @Test
    void listValidationsSendsThePageAsQueryParameters() {
        answer("/v1/fund_accounts/validations", 200, "{\"items\": []}");

        assertThat(razorpayXClient.listValidations("acc", 100, 200)).isPresent();
        assertThat(receivedQuery.get()).isEqualTo("account_number=acc&count=100&skip=200");
    }

    @Test
    void anEmptyListAnswerIsEmpty() {
        answer("/v1/fund_accounts/validations", 204, null);

        assertThat(razorpayXClient.listValidations("acc", 100, 0)).isEmpty();
    }

    @Test
    void anEmptyAnswerWhereABodyIsRequiredIsAnExternalServiceError() {
        answer("/v1/fund_accounts/validations/fav_1", 204, null);

        RazorpayXException razorpayXException =
                assertThrows(RazorpayXException.class, () -> razorpayXClient.fetchValidation("fav_1"));

        assertThat(razorpayXException.getErrorCode()).isEqualTo(ErrorCode.EXTERNAL_SERVICE_ERROR);
    }

    @Test
    void anErrorStatusIsAnExternalServiceError() {
        answer("/v1/fund_accounts/validations/fav_1", 400, "{\"error\": {\"code\": \"BAD_REQUEST_ERROR\"}}");

        RazorpayXException razorpayXException =
                assertThrows(RazorpayXException.class, () -> razorpayXClient.fetchValidation("fav_1"));

        assertThat(razorpayXException.getErrorCode()).isEqualTo(ErrorCode.EXTERNAL_SERVICE_ERROR);
    }

    // RazorpayX answers 400 BAD_REQUEST_ERROR when it refuses the request itself; sending it again won't change that.
    @Test
    void aBadRequestIsARejectedRequest() {
        answer("/v1/fund_accounts", 400, "{\"error\": {\"code\": \"BAD_REQUEST_ERROR\"}}");

        RazorpayXRequestRejectedException razorpayXRequestRejectedException = assertThrows(
                RazorpayXRequestRejectedException.class,
                () -> razorpayXClient.createFundAccount(new RazorpayXFundAccountRequest(
                        "cont_1", "bank_account",
                        new RazorpayXBankAccountRequest("Anita Sharma", "HDFC0001234", "50100123456789"))));

        assertThat(razorpayXRequestRejectedException.getErrorCode()).isEqualTo(ErrorCode.EXTERNAL_SERVICE_ERROR);
    }

    @Test
    void tooManyRequestsIsARetryableExternalServiceError() {
        answer("/v1/fund_accounts/validations/fav_1", 429, "{\"error\": {\"code\": \"BAD_REQUEST_ERROR\"}}");

        RazorpayXException razorpayXException =
                assertThrows(RazorpayXException.class, () -> razorpayXClient.fetchValidation("fav_1"));

        assertThat(razorpayXException).isNotInstanceOf(RazorpayXRequestRejectedException.class);
        assertThat(razorpayXException.getErrorCode()).isEqualTo(ErrorCode.EXTERNAL_SERVICE_ERROR);
    }

    @Test
    void aServerErrorIsARetryableExternalServiceError() {
        answer("/v1/fund_accounts/validations/fav_1", 500, "{\"error\": {\"code\": \"SERVER_ERROR\"}}");

        RazorpayXException razorpayXException =
                assertThrows(RazorpayXException.class, () -> razorpayXClient.fetchValidation("fav_1"));

        assertThat(razorpayXException).isNotInstanceOf(RazorpayXRequestRejectedException.class);
        assertThat(razorpayXException.getErrorCode()).isEqualTo(ErrorCode.EXTERNAL_SERVICE_ERROR);
    }

    @Test
    void anUnreachableVendorIsExternalServiceUnavailable() {
        String unreachableBaseUrl = "http://127.0.0.1:" + httpServer.getAddress().getPort();
        httpServer.stop(0);
        RazorpayXClient unreachableRazorpayXClient = razorpayXClientAt(unreachableBaseUrl);

        RazorpayXException razorpayXException =
                assertThrows(RazorpayXException.class, () -> unreachableRazorpayXClient.fetchValidation("fav_1"));

        assertThat(razorpayXException.getErrorCode()).isEqualTo(ErrorCode.EXTERNAL_SERVICE_UNAVAILABLE);
    }

    private void answer(String path, int status, String body) {
        httpServer.createContext(path, httpExchange -> {
            try (httpExchange) {
                recordRequest(httpExchange);
                if (body == null) {
                    httpExchange.sendResponseHeaders(status, -1);
                    return;
                }
                byte[] responseBody = body.getBytes(StandardCharsets.UTF_8);
                httpExchange.getResponseHeaders().set("Content-Type", "application/json");
                httpExchange.sendResponseHeaders(status, responseBody.length);
                httpExchange.getResponseBody().write(responseBody);
            }
        });
    }

    private void recordRequest(HttpExchange httpExchange) throws IOException {
        receivedRequestBody.set(new String(httpExchange.getRequestBody().readAllBytes(), StandardCharsets.UTF_8));
        receivedAuthorization.set(httpExchange.getRequestHeaders().getFirst("Authorization"));
        receivedQuery.set(httpExchange.getRequestURI().getRawQuery());
    }

    private static RazorpayXClient razorpayXClientAt(String baseUrl) {
        return new RazorpayXConfig().razorpayXClient(new RazorpayXProperties(
                baseUrl, "key", "secret", "account", "webhook", 70.0, Duration.ofSeconds(1), Duration.ofSeconds(1)));
    }
}
