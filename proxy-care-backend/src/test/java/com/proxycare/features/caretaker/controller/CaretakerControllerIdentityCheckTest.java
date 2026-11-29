package com.proxycare.features.caretaker.controller;

import static com.proxycare.support.ApiErrorAssert.assertApiError;
import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Duration;
import java.time.ZonedDateTime;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.springframework.test.web.servlet.ResultActions;

/**
 * PUT /api/v1/caretakers/me/identity-check (C4: photo and video KYC call) and PUT /api/v1/caretakers/me/vkyc-booking
 * (C6: reschedule the call while under review). The call time is any future time.
 */
class CaretakerControllerIdentityCheckTest extends CaretakerControllerTestBase {

    // ---- PUT /me/identity-check ----

    @Test
    void photoAndCallTimeAreSavedAndTheChecklistMovesToStepFour() throws Exception {
        insertOnboardingCaretakerAt(3);
        ZonedDateTime vkycSlotAt = futureSlot();

        ResultActions onboardingProgress = putAsCaretaker(IDENTITY_CHECK_PATH, identityCheckBody(photoPath(), vkycSlotAt))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.stepNumber").value(4))
                .andExpect(jsonPath("$.steps[2].state").value("DONE"))
                .andExpect(jsonPath("$.steps[3].state").value("CURRENT"));

        assertThat(readZonedDateTime(onboardingProgress, "$.vkycSlotAt")).isEqualTo(vkycSlotAt);
        assertThat(testDb.caretakerPhotoStoragePathOf(caretakerId)).isEqualTo(photoPath());
        assertThat(caretakerRow().kycStep()).isEqualTo(4);
    }

    @Test
    void aCallTimeWithAnOffsetIsTheSameMomentInTheResponse() throws Exception {
        insertOnboardingCaretakerAt(3);
        ZonedDateTime vkycSlotAt = ZonedDateTime.parse("2026-01-16T10:00:00+05:30");

        ResultActions onboardingProgress = putAsCaretaker(IDENTITY_CHECK_PATH, identityCheckBody(photoPath(), vkycSlotAt))
                .andExpect(status().isOk());

        assertThat(readZonedDateTime(onboardingProgress, "$.vkycSlotAt")).isEqualTo(vkycSlotAt);
    }

    @Test
    void savingAgainReplacesThePhotoAndTheCallTime() throws Exception {
        insertOnboardingCaretakerAt(3);
        putAsCaretaker(IDENTITY_CHECK_PATH, identityCheckBody(photoPath(), futureSlot())).andExpect(status().isOk());
        String newPhotoPath = caretakerId + "/photo-2.jpg";
        ZonedDateTime newVkycSlotAt = futureSlot().plus(Duration.ofDays(1));

        ResultActions onboardingProgress = putAsCaretaker(
                        IDENTITY_CHECK_PATH, identityCheckBody(newPhotoPath, newVkycSlotAt))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.stepNumber").value(4));

        assertThat(readZonedDateTime(onboardingProgress, "$.vkycSlotAt")).isEqualTo(newVkycSlotAt);
        assertThat(testDb.caretakerPhotoStoragePathOf(caretakerId)).isEqualTo(newPhotoPath);
        assertThat(testDb.count("files")).isEqualTo(1);
    }

    @Test
    void aCallTimeInThePastIsRejected() throws Exception {
        insertOnboardingCaretakerAt(3);

        assertApiError(putAsCaretaker(IDENTITY_CHECK_PATH,
                        identityCheckBody(photoPath(), ZonedDateTime.now(mutableClock).minus(Duration.ofMinutes(1)))),
                        400, "VALIDATION_FAILED")
                .andExpect(jsonPath("$.fieldErrors.vkycSlotAt").value("must be in the future"));

        assertThat(caretakerRow().kycStep()).isEqualTo(3);
        assertThat(testDb.count("files")).isZero();
    }

    @Test
    void aCallTimeOfRightNowIsRejected() throws Exception {
        insertOnboardingCaretakerAt(3);

        assertApiError(putAsCaretaker(IDENTITY_CHECK_PATH,
                        identityCheckBody(photoPath(), ZonedDateTime.now(mutableClock))), 400, "VALIDATION_FAILED")
                .andExpect(jsonPath("$.fieldErrors.vkycSlotAt").exists());
    }

    @Test
    void aPhotoThatIsNotJpegOrPngIsRejected() throws Exception {
        insertOnboardingCaretakerAt(3);

        assertApiError(putAsCaretaker(IDENTITY_CHECK_PATH, identityCheckBody(photoPath(), futureSlot())
                        .replace("image/jpeg", "image/gif")), 400, "VALIDATION_FAILED")
                .andExpect(jsonPath("$['fieldErrors']['photo.mimeType']").value("must be image/jpeg or image/png"));
    }

    @Test
    void aPhotoOverTenMegabytesIsRejected() throws Exception {
        insertOnboardingCaretakerAt(3);

        assertApiError(putAsCaretaker(IDENTITY_CHECK_PATH, identityCheckBody(photoPath(), futureSlot())
                        .replace("\"sizeBytes\": 2048", "\"sizeBytes\": 10485761")), 400, "VALIDATION_FAILED")
                .andExpect(jsonPath("$['fieldErrors']['photo.sizeBytes']").exists());
    }

    @Test
    void aMissingPhotoAndCallTimeAreEachReported() throws Exception {
        insertOnboardingCaretakerAt(3);

        assertApiError(putAsCaretaker(IDENTITY_CHECK_PATH, "{}"), 400, "VALIDATION_FAILED")
                .andExpect(jsonPath("$.fieldErrors.photo").exists())
                .andExpect(jsonPath("$.fieldErrors.vkycSlotAt").exists());
    }

    // The app uploads to caretaker-photos under <auth uid>/; a path outside the caller's folder is never recorded.
    @Test
    void aPhotoInAnotherCaretakersFolderIsRejected() throws Exception {
        insertOnboardingCaretakerAt(3);

        assertPhotoPathNotOwned(UUID.randomUUID() + "/photo.jpg");
    }

    @Test
    void aPhotoOutsideAnyFolderIsRejected() throws Exception {
        insertOnboardingCaretakerAt(3);

        assertPhotoPathNotOwned("photo.jpg");
    }

    @Test
    void aPhotoPathClimbingOutOfTheCallersFolderIsRejected() throws Exception {
        insertOnboardingCaretakerAt(3);

        assertPhotoPathNotOwned(caretakerId + "/../" + UUID.randomUUID() + "/x.jpg");
    }

    // %s is the caller's id.
    @ParameterizedTest
    @ValueSource(strings = {"%s/", "/%s/photo.jpg", "%s//photo.jpg", "%s/a/../photo.jpg", "%s\\photo.jpg",
            "%s/%%2e%%2e/photo.jpg", "%sphoto.jpg", "%s/photo\0.jpg", "%s/photo\n.jpg"})
    void aPhotoPathThatIsNotAPlainPathInTheCallersFolderIsRejected(String storagePathPattern) throws Exception {
        insertOnboardingCaretakerAt(3);

        assertPhotoPathNotOwned(storagePathPattern.formatted(caretakerId));
    }

    @Test
    void neverChangesSomeoneElsesPhoto() throws Exception {
        UUID otherCaretakerId = UUID.randomUUID();
        insertCaretakerProfile(otherCaretakerId, OTHER_PHONE);
        testDb.insertOnboardingCaretaker(otherCaretakerId, 3);
        String otherPhotoPath = otherCaretakerId + "/photo.jpg";
        putAs(otherCaretakerId, OTHER_PHONE, IDENTITY_CHECK_PATH, identityCheckBody(otherPhotoPath, futureSlot()))
                .andExpect(status().isOk());
        insertOnboardingCaretakerAt(3);

        putAsCaretaker(IDENTITY_CHECK_PATH, identityCheckBody(photoPath(), futureSlot())).andExpect(status().isOk());

        assertThat(testDb.caretakerPhotoStoragePathOf(otherCaretakerId)).isEqualTo(otherPhotoPath);
        assertThat(testDb.caretakerPhotoStoragePathOf(caretakerId)).isEqualTo(photoPath());
        assertThat(testDb.count("files")).isEqualTo(2);
    }

    @Test
    void identityCheckIsLockedUntilBasicInformationIsSaved() throws Exception {
        insertOnboardingCaretakerAt(2);

        assertApiError(putAsCaretaker(IDENTITY_CHECK_PATH, identityCheckBody(photoPath(), futureSlot())),
                409, "KYC_STEP_LOCKED");

        assertThat(testDb.count("files")).isZero();
    }

    @Test
    void identityCheckIsLockedOnceSubmitted() throws Exception {
        insertCaretakerProfile(caretakerId, PHONE);
        testDb.insertCaretaker(caretakerId, "PENDING", "SUBMITTED", "PENDING", "PENDING", 4);

        assertApiError(putAsCaretaker(IDENTITY_CHECK_PATH, identityCheckBody(photoPath(), futureSlot())),
                409, "KYC_STEP_LOCKED");
    }

    @Test
    void identityCheckForACaretakerWithoutARowIsCaretakerNotFound() throws Exception {
        insertCaretakerProfile(caretakerId, PHONE);

        assertApiError(putAsCaretaker(IDENTITY_CHECK_PATH, identityCheckBody(photoPath(), futureSlot())),
                404, "CARETAKER_NOT_FOUND");
    }

    @Test
    void identityCheckByAUserOnlyAccountIsAccessDenied() throws Exception {
        testDb.insertProfile(caretakerId, PHONE, "USER");
        testDb.insertOnboardingCaretaker(caretakerId, 3);

        assertApiError(putAsCaretaker(IDENTITY_CHECK_PATH, identityCheckBody(photoPath(), futureSlot())),
                403, "ACCESS_DENIED");
    }

    @Test
    void identityCheckNeedsAToken() throws Exception {
        assertApiError(putWithoutToken(IDENTITY_CHECK_PATH, identityCheckBody(photoPath(), futureSlot())),
                401, "UNAUTHENTICATED");
    }

    // ---- PUT /me/vkyc-booking ----

    @Test
    void submittedCaretakerWaitingForTheCallCanRebookIt() throws Exception {
        insertSubmittedCaretaker("PENDING");
        ZonedDateTime newVkycSlotAt = futureSlot().plus(Duration.ofDays(2));

        ResultActions onboardingProgress = putAsCaretaker(VKYC_BOOKING_PATH, vkycBookingBody(newVkycSlotAt))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.onboardingStatus").value("SUBMITTED"))
                .andExpect(jsonPath("$.stepNumber").value(4));

        assertThat(readZonedDateTime(onboardingProgress, "$.vkycSlotAt")).isEqualTo(newVkycSlotAt);
        assertThat(readZonedDateTime(getAsCaretaker(ONBOARDING_PATH), "$.vkycSlotAt")).isEqualTo(newVkycSlotAt);
    }

    @Test
    void rebookingIntoThePastIsRejected() throws Exception {
        insertSubmittedCaretaker("PENDING");

        assertApiError(putAsCaretaker(VKYC_BOOKING_PATH,
                        vkycBookingBody(ZonedDateTime.now(mutableClock).minus(Duration.ofHours(1)))),
                        400, "VALIDATION_FAILED")
                .andExpect(jsonPath("$.fieldErrors.vkycSlotAt").value("must be in the future"));
    }

    // C6 Rescheduling to a time that has passed: the call stays at the time booked before.
    @Test
    void rebookingIntoThePastKeepsTheBookedTime() throws Exception {
        insertSubmittedCaretaker("PENDING");
        ZonedDateTime bookedVkycSlotAt = futureSlot();
        putAsCaretaker(VKYC_BOOKING_PATH, vkycBookingBody(bookedVkycSlotAt)).andExpect(status().isOk());

        assertApiError(putAsCaretaker(VKYC_BOOKING_PATH,
                        vkycBookingBody(ZonedDateTime.now(mutableClock).minus(Duration.ofHours(1)))),
                        400, "VALIDATION_FAILED");

        assertThat(readZonedDateTime(getAsCaretaker(ONBOARDING_PATH), "$.vkycSlotAt")).isEqualTo(bookedVkycSlotAt);
    }

    @Test
    void rebookingWithoutACallTimeIsRejected() throws Exception {
        insertSubmittedCaretaker("PENDING");

        assertApiError(putAsCaretaker(VKYC_BOOKING_PATH, "{}"), 400, "VALIDATION_FAILED")
                .andExpect(jsonPath("$.fieldErrors.vkycSlotAt").exists());
    }

    @Test
    void rebookingIsLockedWhileStillOnboarding() throws Exception {
        insertOnboardingCaretakerAt(4);

        assertApiError(putAsCaretaker(VKYC_BOOKING_PATH, vkycBookingBody(futureSlot())), 409, "KYC_STEP_LOCKED");
    }

    @Test
    void rebookingIsLockedOnceTheVideoIsApproved() throws Exception {
        insertSubmittedCaretaker("APPROVED");

        assertApiError(putAsCaretaker(VKYC_BOOKING_PATH, vkycBookingBody(futureSlot())), 409, "KYC_STEP_LOCKED");
    }

    @Test
    void rebookingIsLockedOnceTheVideoIsRejected() throws Exception {
        insertSubmittedCaretaker("REJECTED");

        assertApiError(putAsCaretaker(VKYC_BOOKING_PATH, vkycBookingBody(futureSlot())), 409, "KYC_STEP_LOCKED");
    }

    @Test
    void rebookingForACaretakerWithoutARowIsCaretakerNotFound() throws Exception {
        insertCaretakerProfile(caretakerId, PHONE);

        assertApiError(putAsCaretaker(VKYC_BOOKING_PATH, vkycBookingBody(futureSlot())), 404, "CARETAKER_NOT_FOUND");
    }

    @Test
    void neverRebooksSomeoneElsesCall() throws Exception {
        UUID otherCaretakerId = UUID.randomUUID();
        insertCaretakerProfile(otherCaretakerId, OTHER_PHONE);
        testDb.insertCaretaker(otherCaretakerId, "PENDING", "SUBMITTED", "PENDING", "PENDING", 4);
        insertCaretakerProfile(caretakerId, PHONE);

        assertApiError(putAsCaretaker(VKYC_BOOKING_PATH, vkycBookingBody(futureSlot())), 404, "CARETAKER_NOT_FOUND");
    }

    @Test
    void rebookingByAUserOnlyAccountIsAccessDenied() throws Exception {
        testDb.insertProfile(caretakerId, PHONE, "USER");
        testDb.insertCaretaker(caretakerId, "PENDING", "SUBMITTED", "PENDING", "PENDING", 4);

        assertApiError(putAsCaretaker(VKYC_BOOKING_PATH, vkycBookingBody(futureSlot())), 403, "ACCESS_DENIED");
    }

    @Test
    void rebookingNeedsAToken() throws Exception {
        assertApiError(putWithoutToken(VKYC_BOOKING_PATH, vkycBookingBody(futureSlot())), 401, "UNAUTHENTICATED");
    }

    private void insertSubmittedCaretaker(String videoVerificationStatus) {
        insertCaretakerProfile(caretakerId, PHONE);
        testDb.insertCaretaker(caretakerId, "PENDING", "SUBMITTED", videoVerificationStatus, "PENDING", 4);
    }

    private void assertPhotoPathNotOwned(String storagePath) throws Exception {
        assertApiError(putAsCaretaker(IDENTITY_CHECK_PATH, identityCheckBody(jsonEscaped(storagePath), futureSlot())),
                400, "PHOTO_PATH_NOT_OWNED");

        assertThat(testDb.count("files")).isZero();
        assertThat(caretakerRow().kycStep()).isEqualTo(3);
    }

    private static String jsonEscaped(String text) {
        return text.replace("\\", "\\\\").replace("\0", "\\u0000").replace("\n", "\\n");
    }

    private String photoPath() {
        return caretakerId + "/photo.jpg";
    }
}
