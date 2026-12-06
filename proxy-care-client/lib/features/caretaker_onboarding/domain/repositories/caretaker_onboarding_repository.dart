import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/basic_information.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/caretaker_details.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/uploaded_photo.dart';

/// The signed-in caretaker's KYC onboarding (`/caretakers/me…`).
abstract interface class CaretakerOnboardingRepository {
  /// The current onboarding progress.
  Future<Result<OnboardingProgress>> fetchOnboardingProgress();

  /// The saved details (C2 pre-fill and the contact number).
  Future<Result<CaretakerDetails>> fetchCaretakerDetails();

  /// Saves C2 and returns the new progress. Fails with the conflict
  /// `EMAIL_ALREADY_IN_USE` when another caretaker has the email.
  Future<Result<OnboardingProgress>> saveBasicInformation(BasicInformation basicInformation);

  /// Saves the uploaded [uploadedPhoto] and books the video KYC call at [callAt];
  /// returns the new progress. Fails with `VkycTimeInPast` when the time
  /// has passed.
  Future<Result<OnboardingProgress>> saveIdentityCheck(UploadedPhoto uploadedPhoto, DateTime callAt);

  /// Moves the booked video KYC call to [callAt]; returns the new
  /// progress. Fails with `VkycTimeInPast` when the time has passed.
  Future<Result<OnboardingProgress>> rescheduleCall(DateTime callAt);
}
