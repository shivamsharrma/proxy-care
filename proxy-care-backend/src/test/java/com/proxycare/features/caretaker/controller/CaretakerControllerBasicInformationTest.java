package com.proxycare.features.caretaker.controller;

import static com.proxycare.support.ApiErrorAssert.assertApiError;
import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

/**
 * PUT /api/v1/caretakers/me/basic-information (C2_basic_information.feature): a valid form is saved straight onto
 * the caretaker and the checklist moves to step 3; an invalid one is a 400 and nothing is stored.
 */
class CaretakerControllerBasicInformationTest extends CaretakerControllerTestBase {

    // Scenario: Save and continue with valid details
    @Test
    void validDetailsAreSavedAndTheChecklistMovesToStepThree() throws Exception {
        insertOnboardingCaretakerAt(2);

        putAsCaretaker(BASIC_INFORMATION_PATH, basicInformationBody("anita@example.com"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.onboardingStatus").value("IN_PROGRESS"))
                .andExpect(jsonPath("$.stepNumber").value(3))
                .andExpect(jsonPath("$.steps[1].state").value("DONE"))
                .andExpect(jsonPath("$.steps[2].state").value("CURRENT"));

        assertThat(caretakerRow().kycStep()).isEqualTo(3);
    }

    // Scenario: Reopening the step shows the saved values
    @Test
    void savedValuesAreTrimmedAndTheEmailLowerCased() throws Exception {
        insertOnboardingCaretakerAt(2);

        putAsCaretaker(BASIC_INFORMATION_PATH, basicInformationBody(" Anita@Example.COM ")).andExpect(status().isOk());

        getAsCaretaker(CARETAKER_PATH)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.fullName").value("Anita Sharma"))
                .andExpect(jsonPath("$.email").value("anita@example.com"))
                .andExpect(jsonPath("$.residentialAddress").value("12 MG Road, Pune"));
    }

    @Test
    void optionalFieldsMayBeLeftOut() throws Exception {
        insertOnboardingCaretakerAt(2);

        putAsCaretaker(BASIC_INFORMATION_PATH, """
                        {"fullName": "Anita Sharma", "sex": "FEMALE", "age": 30, "email": "anita@example.com",
                         "residentialAddress": "12 MG Road, Pune", "occupation": "  "}
                        """)
                .andExpect(status().isOk());

        getAsCaretaker(CARETAKER_PATH)
                .andExpect(jsonPath("$.occupation").isEmpty())
                .andExpect(jsonPath("$.maritalStatus").isEmpty());
    }

    @Test
    void savingAgainLaterNeverMovesTheStepBack() throws Exception {
        insertOnboardingCaretakerAt(4);

        putAsCaretaker(BASIC_INFORMATION_PATH, basicInformationBody("anita@example.com"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.stepNumber").value(4));

        assertThat(caretakerRow().kycStep()).isEqualTo(4);
    }

    @Test
    void theCaretakerMayKeepTheirOwnEmail() throws Exception {
        insertOnboardingCaretakerAt(2);
        putAsCaretaker(BASIC_INFORMATION_PATH, basicInformationBody("anita@example.com")).andExpect(status().isOk());

        putAsCaretaker(BASIC_INFORMATION_PATH, basicInformationBody("anita@example.com")).andExpect(status().isOk());
    }

    // Scenario: Email already used by another caretaker
    @Test
    void anEmailAnotherCaretakerUsesIsRejectedIgnoringCase() throws Exception {
        UUID otherCaretakerId = UUID.randomUUID();
        insertCaretakerProfile(otherCaretakerId, OTHER_PHONE);
        testDb.insertOnboardingCaretaker(otherCaretakerId, 2);
        putAs(otherCaretakerId, OTHER_PHONE, BASIC_INFORMATION_PATH, basicInformationBody("anita@example.com"))
                .andExpect(status().isOk());
        insertOnboardingCaretakerAt(2);

        assertApiError(
                putAsCaretaker(BASIC_INFORMATION_PATH, basicInformationBody("ANITA@example.com")),
                409,
                "EMAIL_ALREADY_IN_USE");

        assertThat(caretakerRow().kycStep()).isEqualTo(2);
    }

    // Scenario Outline: Invalid fields block Save and continue
    @Test
    void anAgeUnderEighteenIsRejected() throws Exception {
        insertOnboardingCaretakerAt(2);

        assertApiError(putAsCaretaker(BASIC_INFORMATION_PATH, basicInformationBody("anita@example.com")
                        .replace("\"age\": 30", "\"age\": 17")), 400, "VALIDATION_FAILED")
                .andExpect(jsonPath("$.fieldErrors.age").exists());

        assertThat(caretakerRow().kycStep()).isEqualTo(2);
    }

    @Test
    void anAgeOverSeventyIsRejected() throws Exception {
        insertOnboardingCaretakerAt(2);

        assertApiError(putAsCaretaker(BASIC_INFORMATION_PATH, basicInformationBody("anita@example.com")
                        .replace("\"age\": 30", "\"age\": 71")), 400, "VALIDATION_FAILED")
                .andExpect(jsonPath("$.fieldErrors.age").exists());
    }

    @Test
    void anEmailWithoutADottedDomainIsRejected() throws Exception {
        insertOnboardingCaretakerAt(2);

        assertApiError(putAsCaretaker(BASIC_INFORMATION_PATH, basicInformationBody("anita@example")),
                        400, "VALIDATION_FAILED")
                .andExpect(jsonPath("$.fieldErrors.email").value("must be a valid email address"));
    }

    @Test
    void aNameWithDigitsIsRejected() throws Exception {
        insertOnboardingCaretakerAt(2);

        assertApiError(putAsCaretaker(BASIC_INFORMATION_PATH, basicInformationBody("anita@example.com")
                        .replace(" Anita Sharma ", "Anita 2")), 400, "VALIDATION_FAILED")
                .andExpect(jsonPath("$.fieldErrors.fullName").exists());
    }

    // Scenario Outline: Boundary ages are accepted
    @ParameterizedTest
    @ValueSource(ints = {18, 19, 70})
    void boundaryAgesAreAccepted(int age) throws Exception {
        insertOnboardingCaretakerAt(2);

        putAsCaretaker(BASIC_INFORMATION_PATH, basicInformationBody("anita@example.com")
                        .replace("\"age\": 30", "\"age\": " + age))
                .andExpect(status().isOk());

        assertThat(caretakerRow().kycStep()).isEqualTo(3);
    }

    // Scenario Outline: Invalid email formats are rejected
    @ParameterizedTest
    @ValueSource(strings = {"anita", "anita@", "anita@example", "@example.com", "anita@@example.com",
            "anita example@mail.com"})
    void invalidEmailFormatsAreRejected(String email) throws Exception {
        insertOnboardingCaretakerAt(2);

        assertApiError(putAsCaretaker(BASIC_INFORMATION_PATH, basicInformationBody(email)), 400, "VALIDATION_FAILED")
                .andExpect(jsonPath("$.fieldErrors.email").value("must be a valid email address"));

        assertThat(caretakerRow().kycStep()).isEqualTo(2);
    }

    // Scenario Outline: Valid email formats are accepted
    @ParameterizedTest
    @ValueSource(strings = {"anita.d@example.com", "anita+care@example.co.in", "ANITA_D@Example.org"})
    void validEmailFormatsAreAccepted(String email) throws Exception {
        insertOnboardingCaretakerAt(2);

        putAsCaretaker(BASIC_INFORMATION_PATH, basicInformationBody(email)).andExpect(status().isOk());

        assertThat(caretakerRow().kycStep()).isEqualTo(3);
    }

    // Scenario Outline: Invalid full name values are rejected
    @ParameterizedTest
    @ValueSource(strings = {"A", "Anita123", "Anita#D"})
    void invalidFullNameValuesAreRejected(String fullName) throws Exception {
        insertOnboardingCaretakerAt(2);

        assertApiError(putAsCaretaker(BASIC_INFORMATION_PATH, basicInformationBody("anita@example.com")
                        .replace(" Anita Sharma ", fullName)), 400, "VALIDATION_FAILED")
                .andExpect(jsonPath("$.fieldErrors.fullName").exists());

        assertThat(caretakerRow().kycStep()).isEqualTo(2);
    }

    @Test
    void missingRequiredFieldsAreEachReported() throws Exception {
        insertOnboardingCaretakerAt(2);

        assertApiError(putAsCaretaker(BASIC_INFORMATION_PATH, "{}"), 400, "VALIDATION_FAILED")
                .andExpect(jsonPath("$.fieldErrors.fullName").exists())
                .andExpect(jsonPath("$.fieldErrors.sex").exists())
                .andExpect(jsonPath("$.fieldErrors.age").exists())
                .andExpect(jsonPath("$.fieldErrors.email").exists())
                .andExpect(jsonPath("$.fieldErrors.residentialAddress").exists());

        getAsCaretaker(CARETAKER_PATH).andExpect(jsonPath("$.fullName").isEmpty());
    }

    @Test
    void anUnknownSexIsAMalformedRequest() throws Exception {
        insertOnboardingCaretakerAt(2);

        assertApiError(putAsCaretaker(BASIC_INFORMATION_PATH, basicInformationBody("anita@example.com")
                        .replace("FEMALE", "UNKNOWN")), 400, "MALFORMED_REQUEST");
    }

    @Test
    void basicInformationIsLockedOnceSubmitted() throws Exception {
        insertCaretakerProfile(caretakerId, PHONE);
        testDb.insertCaretaker(caretakerId, "PENDING", "SUBMITTED", "PENDING", "PENDING", 4);

        assertApiError(putAsCaretaker(BASIC_INFORMATION_PATH, basicInformationBody("anita@example.com")),
                409, "KYC_STEP_LOCKED");

        getAsCaretaker(CARETAKER_PATH).andExpect(jsonPath("$.fullName").isEmpty());
    }

    // ---- Access control ----

    @Test
    void caretakerWithoutACaretakerRowIsCaretakerNotFound() throws Exception {
        insertCaretakerProfile(caretakerId, PHONE);

        assertApiError(putAsCaretaker(BASIC_INFORMATION_PATH, basicInformationBody("anita@example.com")),
                404, "CARETAKER_NOT_FOUND");
    }

    @Test
    void neverChangesSomeoneElsesCaretaker() throws Exception {
        UUID otherCaretakerId = UUID.randomUUID();
        insertCaretakerProfile(otherCaretakerId, OTHER_PHONE);
        testDb.insertOnboardingCaretaker(otherCaretakerId, 2);
        insertOnboardingCaretakerAt(2);

        putAsCaretaker(BASIC_INFORMATION_PATH, basicInformationBody("anita@example.com")).andExpect(status().isOk());

        assertThat(testDb.caretakerOf(otherCaretakerId).kycStep()).isEqualTo(2);
    }

    @Test
    void userOnlyAccountIsAccessDenied() throws Exception {
        testDb.insertProfile(caretakerId, PHONE, "USER");
        testDb.insertOnboardingCaretaker(caretakerId, 2);

        assertApiError(putAsCaretaker(BASIC_INFORMATION_PATH, basicInformationBody("anita@example.com")),
                403, "ACCESS_DENIED");
    }

    @Test
    void putNeedsAToken() throws Exception {
        assertApiError(putWithoutToken(BASIC_INFORMATION_PATH, basicInformationBody("anita@example.com")),
                401, "UNAUTHENTICATED");
    }
}
