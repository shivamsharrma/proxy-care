import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/platform_providers.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/media/photo_capture.dart';
import '../../../../core/permissions/camera_permission.dart';
import '../../../../shared/models/result.dart';
import '../../caretaker_onboarding_providers.dart';
import '../../domain/entities/onboarding_progress.dart';
import '../../domain/entities/uploaded_photo.dart';
import '../../domain/failures/caretaker_onboarding_failures.dart';
import 'kyc_progress_controller.dart';

/// Why the camera did not open.
enum CameraProblem {
  /// Permission refused this time.
  permissionDenied,

  /// Permission refused for good: only the settings can allow it.
  permissionPermanentlyDenied,

  /// This build has no camera yet (package approval pending).
  unavailable,
}

/// What the Photo & identity check screen (C4) shows.
///
/// PII: holds the photo; it stays in memory and is dropped when the
/// screen closes. Never log it.
final class PhotoIdentityState {
  /// Creates the state.
  const PhotoIdentityState({
    this.capture,
    this.photo,
    this.uploaded,
    this.callAt,
    this.cameraProblem,
    this.isCallTimeInPast = false,
    this.isBooking = false,
    this.bookFailure,
  });

  /// A photo just taken, waiting for "Use photo" or "Retake".
  final CapturedPhoto? capture;

  /// The confirmed photo shown in the frame.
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
    CapturedPhoto? capture,
    bool clearCapture = false,
    CapturedPhoto? photo,
    UploadedPhoto? uploaded,
    bool clearUploaded = false,
    DateTime? callAt,
    CameraProblem? cameraProblem,
    bool? isCallTimeInPast,
    bool? isBooking,
    AppFailure? bookFailure,
  }) => PhotoIdentityState(
    capture: clearCapture ? null : capture ?? this.capture,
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

/// Takes and confirms the photo, holds the call time, and books once per
/// tap.
final class PhotoIdentityController extends Notifier<PhotoIdentityState> {
  @override
  PhotoIdentityState build() => const PhotoIdentityState();

  /// "Take photo", "Retake" or "Retake photo": asks for camera permission,
  /// then opens the camera. Any unconfirmed capture is discarded; a
  /// cancelled camera keeps what was there.
  Future<void> takePhoto() async {
    state = state._copy(clearCapture: true);
    final permission = await ref.read(cameraPermissionProvider).request();
    if (!ref.mounted) return;
    final problem = switch (permission) {
      CameraPermissionStatus.granted => null,
      CameraPermissionStatus.denied => CameraProblem.permissionDenied,
      CameraPermissionStatus.permanentlyDenied => CameraProblem.permissionPermanentlyDenied,
    };
    if (problem != null) {
      state = state._copy(cameraProblem: problem);
      return;
    }
    final result = await ref.read(photoCaptureProvider).takePhoto();
    if (!ref.mounted) return;
    state = switch (result) {
      PhotoCaptured(:final photo) => state._copy(capture: photo),
      PhotoCaptureCancelled() => state._copy(),
      PhotoCaptureUnavailable() => state._copy(cameraProblem: CameraProblem.unavailable),
    };
  }

  /// "Use photo": the capture becomes the profile photo (replacing an
  /// earlier one, which then needs uploading again).
  void confirmPhoto() {
    final capture = state.capture;
    if (capture != null) state = state._copy(photo: capture, clearCapture: true, clearUploaded: true);
  }

  /// "Open settings" after the camera permission was refused.
  Future<void> openSettings() async {
    await ref.read(cameraPermissionProvider).openSettings();
  }

  /// A call time was chosen; it replaces the earlier one.
  void chooseCallTime(DateTime callAt) => state = state._copy(callAt: callAt, isCallTimeInPast: false);

  /// "Book call": uploads the photo (once) and books the call. Returns the
  /// new progress when the screen should move on, or null. After a
  /// booking the state stays "booking" so a late second tap cannot book
  /// again before the screen leaves.
  Future<OnboardingProgress?> book() async {
    final current = state;
    final photo = current.photo;
    final callAt = current.callAt;
    if (!current.canBook || photo == null || callAt == null) return null;
    state = current._copy(isBooking: true);
    final attempt = await ref.read(bookIdentityCheckProvider).call(photo: photo, callAt: callAt, now: ref.read(clockProvider)(), alreadyUploaded: current.uploaded);
    if (!ref.mounted) return null;
    final failed = state._copy(isBooking: false, uploaded: attempt.uploaded);
    switch (attempt.result) {
      case Failure(failure: VkycTimeInPast()):
        state = failed._copy(isCallTimeInPast: true);
        return null;
      case Failure(:final failure):
        state = failed._copy(bookFailure: failure);
        return null;
      case Success(value: final progress):
        ref.read(kycProgressProvider.notifier).record(progress);
        return progress;
    }
  }
}
