package com.proxycare.infrastructure.bank.razorpay.gateway;

import static org.assertj.core.api.Assertions.assertThat;
import static org.junit.jupiter.api.Assertions.assertThrows;

import com.proxycare.common.exception.ErrorCode;
import com.proxycare.infrastructure.bank.model.BankBranch;
import com.proxycare.infrastructure.bank.razorpay.config.RazorpayIfscProperties;
import com.proxycare.infrastructure.bank.razorpay.exception.RazorpayIfscException;
import com.proxycare.infrastructure.bank.razorpay.mapper.RazorpayIfscMapperImpl;
import com.sun.net.httpserver.HttpServer;
import java.io.IOException;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.Optional;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

/** RazorpayIfscDirectory against a local HttpServer standing in for ifsc.razorpay.com. */
class RazorpayIfscDirectoryTest {

    private static final String IFSC = "HDFC0001234";

    private HttpServer httpServer;
    private RazorpayIfscDirectory razorpayIfscDirectory;

    @BeforeEach
    void startHttpServer() throws IOException {
        httpServer = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
        httpServer.start();
        razorpayIfscDirectory = razorpayIfscDirectoryAt("http://127.0.0.1:" + httpServer.getAddress().getPort());
    }

    @AfterEach
    void stopHttpServer() {
        httpServer.stop(0);
    }

    @Test
    void aKnownIfscIsReadFromTheUpperCaseKeys() {
        answer("/" + IFSC, 200, """
                {"IFSC": "HDFC0001234", "BANK": "HDFC Bank", "BRANCH": "ANDHERI EAST", "CITY": "MUMBAI"}
                """);

        Optional<BankBranch> bankBranch = razorpayIfscDirectory.findByIfsc(IFSC);

        assertThat(bankBranch).contains(new BankBranch(IFSC, "HDFC Bank", "ANDHERI EAST"));
    }

    @Test
    void anIfscTheDirectoryDoesNotKnowIsEmpty() {
        answer("/" + IFSC, 404, "\"Not Found\"");

        assertThat(razorpayIfscDirectory.findByIfsc(IFSC)).isEmpty();
    }

    @Test
    void aServerErrorIsAnExternalServiceError() {
        answer("/" + IFSC, 500, "{}");

        RazorpayIfscException razorpayIfscException =
                assertThrows(RazorpayIfscException.class, () -> razorpayIfscDirectory.findByIfsc(IFSC));

        assertThat(razorpayIfscException.getErrorCode()).isEqualTo(ErrorCode.EXTERNAL_SERVICE_ERROR);
    }

    @Test
    void anUnreachableDirectoryIsExternalServiceUnavailable() {
        String unreachableBaseUrl = "http://127.0.0.1:" + httpServer.getAddress().getPort();
        httpServer.stop(0);
        RazorpayIfscDirectory unreachableRazorpayIfscDirectory = razorpayIfscDirectoryAt(unreachableBaseUrl);

        RazorpayIfscException razorpayIfscException =
                assertThrows(RazorpayIfscException.class, () -> unreachableRazorpayIfscDirectory.findByIfsc(IFSC));

        assertThat(razorpayIfscException.getErrorCode()).isEqualTo(ErrorCode.EXTERNAL_SERVICE_UNAVAILABLE);
    }

    private void answer(String path, int status, String body) {
        httpServer.createContext(path, httpExchange -> {
            try (httpExchange) {
                byte[] responseBody = body.getBytes(StandardCharsets.UTF_8);
                httpExchange.getResponseHeaders().set("Content-Type", "application/json");
                httpExchange.sendResponseHeaders(status, responseBody.length);
                httpExchange.getResponseBody().write(responseBody);
            }
        });
    }

    private static RazorpayIfscDirectory razorpayIfscDirectoryAt(String baseUrl) {
        return new RazorpayIfscDirectory(
                new RazorpayIfscProperties(baseUrl, Duration.ofSeconds(1), Duration.ofSeconds(1)),
                new RazorpayIfscMapperImpl());
    }
}
