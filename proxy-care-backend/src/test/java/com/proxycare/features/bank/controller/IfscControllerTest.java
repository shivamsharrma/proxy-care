package com.proxycare.features.bank.controller;

import static com.proxycare.support.ApiErrorAssert.assertApiError;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.proxycare.common.exception.ErrorCode;
import com.proxycare.support.FakeIfscDirectory;
import com.proxycare.support.IntegrationTest;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.springframework.test.web.servlet.ResultActions;

/** GET /api/v1/ifsc/{ifsc}: C5 shows the bank and branch for the IFSC the caretaker types. */
class IfscControllerTest extends IntegrationTest {

    private static final String IFSC_PATH = "/api/v1/ifsc/{ifsc}";
    private static final String PHONE = "+919988776655";

    private final UUID caretakerId = UUID.randomUUID();

    @Test
    void aKnownIfscReturnsItsBankAndBranch() throws Exception {
        testDb.insertProfile(caretakerId, PHONE, "CARETAKER");

        getIfsc(FakeIfscDirectory.KNOWN_IFSC)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.ifsc").value(FakeIfscDirectory.KNOWN_IFSC))
                .andExpect(jsonPath("$.bankName").value(FakeIfscDirectory.KNOWN_BANK_NAME))
                .andExpect(jsonPath("$.branch").value(FakeIfscDirectory.KNOWN_BRANCH));
    }

    // No caretakers row is needed: the lookup reads no caretaker data.
    @Test
    void aCaretakerWithoutACaretakerRowCanLookUpAnIfsc() throws Exception {
        testDb.insertProfile(caretakerId, PHONE, "CARETAKER");

        getIfsc(FakeIfscDirectory.KNOWN_IFSC).andExpect(status().isOk());
    }

    @Test
    void anIfscTheDirectoryDoesNotKnowIsIfscNotFound() throws Exception {
        testDb.insertProfile(caretakerId, PHONE, "CARETAKER");

        assertApiError(getIfsc("SBIN0009999"), 404, "IFSC_NOT_FOUND");
    }

    @Test
    void aMalformedIfscIsRejectedWithoutALookup() throws Exception {
        testDb.insertProfile(caretakerId, PHONE, "CARETAKER");
        fakeIfscDirectory.failWith(ErrorCode.EXTERNAL_SERVICE_ERROR);

        assertApiError(getIfsc("HDFC1001234"), 400, "VALIDATION_FAILED");
        assertApiError(getIfsc("hdfc0001234"), 400, "VALIDATION_FAILED");
    }

    @Test
    void anUnreachableDirectoryIsServiceUnavailable() throws Exception {
        testDb.insertProfile(caretakerId, PHONE, "CARETAKER");
        fakeIfscDirectory.failWith(ErrorCode.EXTERNAL_SERVICE_UNAVAILABLE);

        assertApiError(getIfsc(FakeIfscDirectory.KNOWN_IFSC), 503, "EXTERNAL_SERVICE_UNAVAILABLE");
    }

    @Test
    void aFailingDirectoryIsABadGateway() throws Exception {
        testDb.insertProfile(caretakerId, PHONE, "CARETAKER");
        fakeIfscDirectory.failWith(ErrorCode.EXTERNAL_SERVICE_ERROR);

        assertApiError(getIfsc(FakeIfscDirectory.KNOWN_IFSC), 502, "EXTERNAL_SERVICE_ERROR");
    }

    @Test
    void aUserOnlyAccountIsAccessDenied() throws Exception {
        testDb.insertProfile(caretakerId, PHONE, "USER");

        assertApiError(getIfsc(FakeIfscDirectory.KNOWN_IFSC), 403, "ACCESS_DENIED");
    }

    @Test
    void lookupNeedsAToken() throws Exception {
        assertApiError(mockMvc.perform(get(IFSC_PATH, FakeIfscDirectory.KNOWN_IFSC)), 401, "UNAUTHENTICATED");
    }

    private ResultActions getIfsc(String ifsc) throws Exception {
        return mockMvc.perform(get(IFSC_PATH, ifsc).header("Authorization", "Bearer " + testTokens.forUser(caretakerId, PHONE)));
    }
}
