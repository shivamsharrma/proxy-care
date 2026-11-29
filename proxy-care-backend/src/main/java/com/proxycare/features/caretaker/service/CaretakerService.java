package com.proxycare.features.caretaker.service;

import com.proxycare.common.security.identity.AuthenticatedUser;
import com.proxycare.common.security.identity.ISecurityIdentityProvider;
import com.proxycare.features.caretaker.dto.request.PhotoFileRequest;
import com.proxycare.features.caretaker.dto.request.SaveBasicInformationRequest;
import com.proxycare.features.caretaker.dto.request.SaveIdentityCheckRequest;
import com.proxycare.features.caretaker.dto.request.VkycBookingRequest;
import com.proxycare.features.caretaker.dto.response.CaretakerResponse;
import com.proxycare.features.caretaker.dto.response.OnboardingProgressResponse;
import com.proxycare.features.caretaker.dto.response.OnboardingStepResponse;
import com.proxycare.features.caretaker.entity.BankVerificationRequestEntity;
import com.proxycare.features.caretaker.entity.CaretakerEntity;
import com.proxycare.features.caretaker.entity.FileEntity;
import com.proxycare.features.caretaker.enums.*;
import com.proxycare.features.caretaker.exception.CaretakerNotFoundException;
import com.proxycare.features.caretaker.exception.EmailAlreadyInUseException;
import com.proxycare.features.caretaker.exception.KycStepLockedException;
import com.proxycare.features.caretaker.exception.PhotoPathNotOwnedException;
import com.proxycare.features.caretaker.interfaces.ICaretakerService;
import com.proxycare.features.caretaker.mapper.CaretakerMapper;
import com.proxycare.features.caretaker.repository.BankVerificationRequestRepository;
import com.proxycare.features.caretaker.repository.CaretakerRepository;
import com.proxycare.features.caretaker.repository.FileRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Arrays;
import java.util.List;
import java.util.UUID;
import java.util.regex.Pattern;

@Service
@RequiredArgsConstructor
public class CaretakerService implements ICaretakerService {

    private static final int TOTAL_STEPS = OnboardingStep.values().length;
    private static final int BASIC_INFORMATION_STEP_NUMBER = OnboardingStep.BASIC_INFORMATION.getStepNumber();
    private static final int PHOTO_AND_VIDEO_KYC_STEP_NUMBER = OnboardingStep.PHOTO_AND_VIDEO_KYC.getStepNumber();
    private static final int PAYOUT_ACCOUNT_STEP_NUMBER = OnboardingStep.PAYOUT_ACCOUNT.getStepNumber();
    private static final String STORAGE_PATH_SEPARATOR = "/";
    private static final String PARENT_DIRECTORY = "..";
    private static final String BACKSLASH = "\\";
    private static final String PERCENT = "%";
    // NUL, newline, tab, DEL and the rest: never part of a real file name, and NUL can't be stored in text.
    private static final Pattern CONTROL_CHARACTER = Pattern.compile("\\p{Cntrl}");
    private static final int KEEP_EMPTY_SEGMENTS = -1;

    private final CaretakerRepository caretakerRepository;
    private final FileRepository fileRepository;
    private final BankVerificationRequestRepository bankVerificationRequestRepository;
    private final CaretakerMapper caretakerMapper;
    private final ISecurityIdentityProvider securityIdentityProvider;

    private static CaretakerEntity buildOnboardingCaretakerEntity(AuthenticatedUser authenticatedUser) {
        CaretakerEntity caretakerEntity = new CaretakerEntity();
        caretakerEntity.setProfileId(authenticatedUser.userId());
        caretakerEntity.setContactNumber(authenticatedUser.phone());
        caretakerEntity.setStatus(CaretakerStatus.PENDING);
        caretakerEntity.setOnboardingStatus(OnboardingStatus.IN_PROGRESS);
        caretakerEntity.setVideoVerificationStatus(VideoVerificationStatus.PENDING);
        caretakerEntity.setKycStep(BASIC_INFORMATION_STEP_NUMBER);
        return caretakerEntity;
    }

    private static FileEntity buildCaretakerPhotoFileEntity(UUID profileId) {
        FileEntity fileEntity = new FileEntity();
        fileEntity.setOwnerId(profileId);
        fileEntity.setKind(FileKind.CARETAKER_PHOTO);
        return fileEntity;
    }

    private static void updateBasicInformation(
            CaretakerEntity caretakerEntity, SaveBasicInformationRequest saveBasicInformationRequest) {
        caretakerEntity.setFullName(saveBasicInformationRequest.fullName());
        caretakerEntity.setSex(saveBasicInformationRequest.sex());
        caretakerEntity.setAge(saveBasicInformationRequest.age());
        caretakerEntity.setEmail(saveBasicInformationRequest.email());
        caretakerEntity.setResidentialAddress(saveBasicInformationRequest.residentialAddress());
        caretakerEntity.setOccupation(saveBasicInformationRequest.occupation());
        caretakerEntity.setMaritalStatus(saveBasicInformationRequest.maritalStatus());
    }

    private static void updatePhotoFile(FileEntity fileEntity, PhotoFileRequest photoFileRequest) {
        fileEntity.setStoragePath(photoFileRequest.storagePath());
        fileEntity.setFileName(photoFileRequest.fileName());
        fileEntity.setMimeType(photoFileRequest.mimeType());
        fileEntity.setSizeBytes(photoFileRequest.sizeBytes());
    }

    private static OnboardingStepState toOnboardingStepState(
            OnboardingStep onboardingStep, int currentStepNumber, boolean checklistFinished) {
        int onboardingStepNumber = onboardingStep.getStepNumber();
        if (checklistFinished || onboardingStepNumber < currentStepNumber) {
            return OnboardingStepState.DONE;
        }
        return onboardingStepNumber == currentStepNumber ? OnboardingStepState.CURRENT : OnboardingStepState.TODO;
    }

    @Override
    @Transactional
    public void ensureCurrentCaretaker() {
        AuthenticatedUser authenticatedUser = securityIdentityProvider.getAuthenticatedUser();
        if (caretakerRepository.existsByProfileId(authenticatedUser.userId())) {
            return;
        }

        caretakerRepository.save(buildOnboardingCaretakerEntity(authenticatedUser));
    }

    @Override
    @Transactional(readOnly = true)
    public OnboardingProgressResponse getCurrentOnboardingProgress() {
        return toOnboardingProgressResponse(findCurrentCaretakerEntity());
    }

    @Override
    @Transactional(readOnly = true)
    public CaretakerResponse getCurrentCaretaker() {
        return caretakerMapper.toCaretakerResponse(findCurrentCaretakerEntity());
    }

    @Override
    @Transactional
    public OnboardingProgressResponse saveCurrentBasicInformation(SaveBasicInformationRequest saveBasicInformationRequest) {
        CaretakerEntity caretakerEntity = findCurrentCaretakerEntity();
        if (caretakerEntity.getOnboardingStatus() != OnboardingStatus.IN_PROGRESS) {
            throw new KycStepLockedException();
        }
        if (caretakerRepository.existsByEmailIgnoreCaseAndIdNot(
                saveBasicInformationRequest.email(), caretakerEntity.getId())) {
            throw new EmailAlreadyInUseException();
        }

        updateBasicInformation(caretakerEntity, saveBasicInformationRequest);
        caretakerEntity.setKycStep(Math.max(caretakerEntity.getKycStep(), PHOTO_AND_VIDEO_KYC_STEP_NUMBER));

        CaretakerEntity savedCaretakerEntity = caretakerRepository.save(caretakerEntity);
        return toOnboardingProgressResponse(savedCaretakerEntity);
    }

    @Override
    @Transactional
    public OnboardingProgressResponse saveCurrentIdentityCheck(SaveIdentityCheckRequest saveIdentityCheckRequest) {
        CaretakerEntity caretakerEntity = findCurrentCaretakerEntity();
        boolean basicInformationDone = caretakerEntity.getKycStep() >= PHOTO_AND_VIDEO_KYC_STEP_NUMBER;
        if (!basicInformationDone || caretakerEntity.getOnboardingStatus() != OnboardingStatus.IN_PROGRESS) {
            throw new KycStepLockedException();
        }
        PhotoFileRequest photoFileRequest = saveIdentityCheckRequest.photo();
        if (!isPlainPathInOwnFolder(photoFileRequest.storagePath(), caretakerEntity.getProfileId())) {
            throw new PhotoPathNotOwnedException();
        }

        FileEntity photoFileEntity = fileRepository
                .findByOwnerIdAndKind(caretakerEntity.getProfileId(), FileKind.CARETAKER_PHOTO)
                .orElseGet(() -> buildCaretakerPhotoFileEntity(caretakerEntity.getProfileId()));
        updatePhotoFile(photoFileEntity, photoFileRequest);
        FileEntity savedPhotoFileEntity = fileRepository.save(photoFileEntity);

        caretakerEntity.setPhotoFileId(savedPhotoFileEntity.getId());
        caretakerEntity.setVkycSlotAt(saveIdentityCheckRequest.vkycSlotAt());
        caretakerEntity.setKycStep(Math.max(caretakerEntity.getKycStep(), PAYOUT_ACCOUNT_STEP_NUMBER));

        CaretakerEntity savedCaretakerEntity = caretakerRepository.save(caretakerEntity);
        return toOnboardingProgressResponse(savedCaretakerEntity);
    }

    @Override
    @Transactional
    public OnboardingProgressResponse rebookCurrentVkycCall(VkycBookingRequest vkycBookingRequest) {
        CaretakerEntity caretakerEntity = findCurrentCaretakerEntity();
        boolean submitted = caretakerEntity.getOnboardingStatus() == OnboardingStatus.SUBMITTED;
        boolean videoPending = caretakerEntity.getVideoVerificationStatus() == VideoVerificationStatus.PENDING;
        if (!submitted || !videoPending) {
            throw new KycStepLockedException();
        }

        caretakerEntity.setVkycSlotAt(vkycBookingRequest.vkycSlotAt());

        CaretakerEntity savedCaretakerEntity = caretakerRepository.save(caretakerEntity);
        return toOnboardingProgressResponse(savedCaretakerEntity);
    }

    private CaretakerEntity findCurrentCaretakerEntity() {
        return caretakerRepository.findByProfileId(securityIdentityProvider.getAuthenticatedUserId())
                .orElseThrow(CaretakerNotFoundException::new);
    }

    private OnboardingProgressResponse toOnboardingProgressResponse(CaretakerEntity caretakerEntity) {
        boolean checklistFinished = caretakerEntity.getOnboardingStatus() != OnboardingStatus.IN_PROGRESS;
        int stepNumber = checklistFinished ? TOTAL_STEPS : caretakerEntity.getKycStep();
        List<OnboardingStepResponse> onboardingStepResponses = Arrays.stream(OnboardingStep.values())
                .map(onboardingStep -> new OnboardingStepResponse(
                        onboardingStep, toOnboardingStepState(onboardingStep, stepNumber, checklistFinished)))
                .toList();

        return caretakerMapper.toOnboardingProgressResponse(
                caretakerEntity, stepNumber, TOTAL_STEPS, onboardingStepResponses, findBankFailureReason(caretakerEntity));
    }

    private BankVerificationFailureReason findBankFailureReason(CaretakerEntity caretakerEntity) {
        if (caretakerEntity.getBankVerificationStatus() != BankVerificationStatus.FAILED) {
            return null;
        }
        return bankVerificationRequestRepository.findFirstByCaretakerIdOrderByCreatedAtDesc(caretakerEntity.getId())
                .map(BankVerificationRequestEntity::getFailureReason)
                .orElse(null);
    }

    /**
     * The app may upload only under {@code <its user id>/} in caretaker-photos (the bucket's policy), so a reported
     * path is the caller's photo only if it is a plain path below that folder: no {@code ..} or empty segment, and
     * no backslash or percent sign that storage or a client could read as another separator or an encoded one, and
     * no control character.
     */
    private static boolean isPlainPathInOwnFolder(String storagePath, UUID profileId) {
        String ownFolderPrefix = profileId + STORAGE_PATH_SEPARATOR;
        if (!storagePath.startsWith(ownFolderPrefix) || containsCharacterStorageCouldMisread(storagePath)) {
            return false;
        }
        return Arrays.stream(storagePath.split(STORAGE_PATH_SEPARATOR, KEEP_EMPTY_SEGMENTS))
                .noneMatch(pathSegment -> pathSegment.isEmpty() || pathSegment.equals(PARENT_DIRECTORY));
    }

    private static boolean containsCharacterStorageCouldMisread(String storagePath) {
        return storagePath.contains(BACKSLASH)
                || storagePath.contains(PERCENT)
                || CONTROL_CHARACTER.matcher(storagePath).find();
    }
}
