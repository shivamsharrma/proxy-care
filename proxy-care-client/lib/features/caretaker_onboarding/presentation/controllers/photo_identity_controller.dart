import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:proxy_care_client/core/di/platform_providers.dart';
import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/core/media/photo_capture.dart';
import 'package:proxy_care_client/core/permissions/camera_permission.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/providers/caretaker_onboarding_providers.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/uploaded_photo.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/failures/caretaker_onboarding_failures.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/controllers/kyc_progress_controller.dart';

/// Why the camera did not open.
enum CameraProblem {
  /// Permission refused this time.
  permissionDenied,

  /// Permission refused for good: only the settings can allow it.
  permissionPermanentlyDenied,

  /// No camera, or it could not be opened.
  unavailable,
}

/// What the Photo & identity check screen (C4) shows.
///
/// PII: holds the photo; it stays in memory and is dropped when the
/// screen closes. Never log it.
final class PhotoIdentityState {
  const PhotoIdentityState({
    this.photo,
    this.uploaded,
    this.callAt,
    this.cameraProblem,
    this.isCallTimeInPast = false,
    this.isBooking = false,
    this.bookFailure,
  });

  /// The confirmed photo shown in the frame ("Use photo" on the camera
  /// screen).
  final CapturedPhoto? photo;

  /// [photo] once uploaded, reused when booking is retried.
  final UploadedPhoto? uploaded;

  /// The chosen call time (a UTC instant).
  final DateTime? callAt;

  /// Why the camera did not open, or null.
  final CameraProblem? cameraProblem;

  /// Whether to show "Choose a time in the future" under the call time.
  final bool isCallTimeInPast;

  /// Whether the photo is uploading or the call is being booked.
  final bool isBooking;

  /// Why the last booking failed (other than the time), or null.
  final AppFailure? bookFailure;

  /// Book call is enabled: a confirmed photo, a call time, nothing in
  /// flight.
  bool get canBook => photo != null && callAt != null && !isBooking;

  PhotoIdentityState _copy({
    CapturedPhoto? photo,
    UploadedPhoto? uploaded,
    bool clearUploaded = false,
    DateTime? callAt,
    CameraProblem? cameraProblem,
    bool? isCallTimeInPast,
    bool? isBooking,
    AppFailure? bookFailure,
  }) => PhotoIdentityState(
    photo: photo ?? this.photo,
    uploaded: clearUploaded ? null : uploaded ?? this.uploaded,
    callAt: callAt ?? this.callAt,
    cameraProblem: cameraProblem,
    isCallTimeInPast: isCallTimeInPast ?? this.isCallTimeInPast,
    isBooking: isBooking ?? this.isBooking,
    bookFailure: bookFailure,
  );
}

/// The Photo & identity check screen's state; dropped when it closes.
final photoIdentityProvider = NotifierProvider.autoDispose<PhotoIdentityController, PhotoIdentityState>(
  PhotoIdentityController.new,
);

/// Takes the photo, holds the call time, and books once per tap.
final class PhotoIdentityController extends Notifier<PhotoIdentityState> {
  @override
  PhotoIdentityState build() => const PhotoIdentityState();

  /// "Take photo" or "Retake photo": asks for camera permission, then opens
  /// the camera, where the person takes, retakes and confirms the photo. A
  /// confirmed photo replaces an earlier one, which then needs uploading
  /// again; a cancelled camera keeps what was there.
  Future<void> takePhoto() async {
    final cameraPermissionStatus = await ref.read(cameraPermissionProvider).request();
    if (!ref.mounted) return;
    final cameraProblem = switch (cameraPermissionStatus) {
      CameraPermissionStatus.granted => null,
      CameraPermissionStatus.denied => CameraProblem.permissionDenied,
      CameraPermissionStatus.permanentlyDenied => CameraProblem.permissionPermanentlyDenied,
    };
    if (cameraProblem != null) {
      state = state._copy(cameraProblem: cameraProblem);
      return;
    }
    final photoCaptureResult = await ref.read(photoCaptureProvider).takePhoto();
    if (!ref.mounted) return;
    state = switch (photoCaptureResult) {
      PhotoCaptured(:final photo) => state._copy(photo: photo, clearUploaded: true),
      PhotoCaptureCancelled() => state._copy(),
      PhotoCaptureDenied() => state._copy(cameraProblem: CameraProblem.permissionDenied),
      PhotoCaptureUnavailable() => state._copy(cameraProblem: CameraProblem.unavailable),
    };
  }

  /// "Open settings" after the camera permission was refused.
  Future<void> openSettings() async {
    await ref.read(cameraPermissionProvider).openSettings();
  }

  /// A call time was chosen; it replaces the earlier one.
  void chooseCallTime(DateTime chosenCallAt) => state = state._copy(callAt: chosenCallAt, isCallTimeInPast: false);

  /// "Book call": uploads the photo (once) and books the call. Returns the
  /// new progress when the screen should move on, or null. After a
  /// booking the state stays "booking" so a late second tap cannot book
  /// again before the screen leaves.
  Future<OnboardingProgress?> book() async {
    final photoIdentityState = state;
    final capturedPhoto = photoIdentityState.photo;
    final selectedCallAt = photoIdentityState.callAt;
    if (!photoIdentityState.canBook || capturedPhoto == null || selectedCallAt == null) return null;
    state = photoIdentityState._copy(isBooking: true);
    final identityCheckAttempt = await ref
        .read(bookIdentityCheckProvider)
        .call(capturedPhoto: capturedPhoto, callAt: selectedCallAt, now: ref.read(clockProvider)(), alreadyUploaded: photoIdentityState.uploaded);
    if (!ref.mounted) return null;
    final stateAfterAttempt = state._copy(isBooking: false, uploaded: identityCheckAttempt.uploaded);
    switch (identityCheckAttempt.result) {
      case Failure(failure: VkycTimeInPast()):
        state = stateAfterAttempt._copy(isCallTimeInPast: true);
        return null;
      case Failure(:final failure):
        state = stateAfterAttempt._copy(bookFailure: failure);
        return null;
      case Success(value: final onboardingProgress):
        ref.read(kycProgressProvider.notifier).record(onboardingProgress);
        return onboardingProgress;
    }
  }
}
