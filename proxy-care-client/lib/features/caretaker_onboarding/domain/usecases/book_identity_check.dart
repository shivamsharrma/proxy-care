import 'package:proxy_care_client/core/media/photo_capture.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/uploaded_photo.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/vkyc_booking_window.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/failures/caretaker_onboarding_failures.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/repositories/caretaker_onboarding_repository.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/repositories/caretaker_photo_uploader.dart';

/// What a booking attempt did: its [result], and the photo uploaded on the
/// way (kept even when the booking failed, so a retry does not upload the
/// same photo again).
final class IdentityCheckAttempt {
  /// Creates the outcome.
  const IdentityCheckAttempt({required this.result, this.uploaded});

  /// The new progress, or why booking failed.
  final Result<OnboardingProgress> result;

  /// The uploaded photo, or null when the upload did not happen or failed.
  final UploadedPhoto? uploaded;
}

/// C4 Book call: checks the call time is still in the future, uploads the
/// photo (unless [alreadyUploaded]), then saves the photo and the call
/// time.
final class BookIdentityCheck {
  /// Creates the use case.
  const BookIdentityCheck({required this.onboarding, required this.uploader});

  /// The caretaker's onboarding.
  final CaretakerOnboardingRepository onboarding;

  /// The photo storage.
  final CaretakerPhotoUploader uploader;

  /// Books the call at [callAt] with [photo]; [now] is the current time.
  Future<IdentityCheckAttempt> call({
    required CapturedPhoto photo,
    required DateTime callAt,
    required DateTime now,
    UploadedPhoto? alreadyUploaded,
  }) async {
    if (VkycBookingWindow.hasPassed(callAt, now)) {
      return IdentityCheckAttempt(result: const Failure(VkycTimeInPast()), uploaded: alreadyUploaded);
    }
    if (alreadyUploaded != null) return _save(alreadyUploaded, callAt);
    return switch (await uploader.upload(photo)) {
      Failure(:final failure) => IdentityCheckAttempt(result: Failure(failure)),
      Success(value: final uploaded) => _save(uploaded, callAt),
    };
  }

  Future<IdentityCheckAttempt> _save(UploadedPhoto uploaded, DateTime callAt) async => IdentityCheckAttempt(
    result: await onboarding.saveIdentityCheck(uploaded, callAt),
    uploaded: uploaded,
  );
}
