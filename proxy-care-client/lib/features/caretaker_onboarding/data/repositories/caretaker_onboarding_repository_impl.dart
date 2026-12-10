import 'package:proxy_care_client/core/error/reporting/error_reporter.dart';
import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/core/error/mapping/repository_guard.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/basic_information.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/caretaker_details.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/onboarding_progress.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/uploaded_photo.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/failures/caretaker_onboarding_failures.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/repositories/caretaker_onboarding_repository.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/datasources/caretaker_api.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/mappers/request/basic_information_request_mapper.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/mappers/request/identity_check_request_mapper.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/mappers/request/vkyc_booking_request_mapper.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/mappers/response/caretaker_response_mapper.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/mappers/response/onboarding_progress_response_mapper.dart';

/// [CaretakerOnboardingRepository] over `/caretakers/me…`.
final class CaretakerOnboardingRepositoryImpl with GuardedRepository implements CaretakerOnboardingRepository {
  const CaretakerOnboardingRepositoryImpl(this.caretakerApi, {required this.errorReporter});

  final CaretakerApi caretakerApi;

  @override
  final ErrorReporter errorReporter;

  @override
  Future<Result<OnboardingProgress>> fetchOnboardingProgress() => guard(() async => (await caretakerApi.fetchOnboardingProgress()).toEntity());

  @override
  Future<Result<CaretakerDetails>> fetchCaretakerDetails() => guard(() async => (await caretakerApi.fetchCaretakerDetails()).toEntity());

  @override
  Future<Result<OnboardingProgress>> saveBasicInformation(BasicInformation basicInformation) async => _emailChecked(
    await guard(() async => (await caretakerApi.saveBasicInformation(basicInformation.toSaveBasicInformationRequest())).toEntity()),
  );

  @override
  Future<Result<OnboardingProgress>> saveIdentityCheck(UploadedPhoto uploadedPhoto, DateTime callAt) async => _callTimeChecked(
    await guard(() async => (await caretakerApi.saveIdentityCheck(uploadedPhoto.toSaveIdentityCheckRequest(callAt))).toEntity()),
  );

  @override
  Future<Result<OnboardingProgress>> rescheduleCall(DateTime callAt) async => _callTimeChecked(
    await guard(() async => (await caretakerApi.rescheduleCall(callAt.toVkycBookingRequest())).toEntity()),
  );

  static Result<OnboardingProgress> _emailChecked(Result<OnboardingProgress> result) => switch (result) {
    Failure(failure: ConflictFailure(code: CaretakerErrorCodes.emailAlreadyInUse)) => const Failure(EmailAlreadyInUse()),
    _ => result,
  };

  /// The server rejects a call time that has passed with
  /// `fieldErrors.vkycSlotAt`: that is [VkycTimeInPast].
  static Result<OnboardingProgress> _callTimeChecked(Result<OnboardingProgress> result) => switch (result) {
    Failure(failure: ValidationFailure(:final fieldErrors)) when fieldErrors.containsKey(CaretakerErrorCodes.vkycSlotAtField) => const Failure(VkycTimeInPast()),
    _ => result,
  };
}
