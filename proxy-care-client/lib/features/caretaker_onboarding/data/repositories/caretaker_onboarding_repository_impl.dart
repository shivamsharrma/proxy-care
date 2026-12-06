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
import 'package:proxy_care_client/features/caretaker_onboarding/data/mappers/caretaker_mappers.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/mappers/onboarding_progress_mapper.dart';

/// [CaretakerOnboardingRepository] over `/caretakers/me…`.
final class CaretakerOnboardingRepositoryImpl implements CaretakerOnboardingRepository {
  /// Creates the repository.
  const CaretakerOnboardingRepositoryImpl(this._api, {required this.errorReporter});

  final CaretakerApi _api;

  /// Receives unexpected failures.
  final ErrorReporter errorReporter;

  @override
  Future<Result<OnboardingProgress>> progress() => _guard(() async => (await _api.fetchOnboardingProgress()).toEntity());

  @override
  Future<Result<CaretakerDetails>> details() => _guard(() async => (await _api.fetchMine()).toEntity());

  @override
  Future<Result<OnboardingProgress>> saveBasicInformation(BasicInformation information) => _guard(
    () async => (await _api.saveBasicInformation(saveBasicInformationRequestOf(information))).toEntity(),
  );

  @override
  Future<Result<OnboardingProgress>> saveIdentityCheck(UploadedPhoto photo, DateTime callAt) async => _callTimeChecked(
    await _guard(() async => (await _api.saveIdentityCheck(saveIdentityCheckRequestOf(photo, callAt))).toEntity()),
  );

  @override
  Future<Result<OnboardingProgress>> rescheduleCall(DateTime callAt) async => _callTimeChecked(
    await _guard(() async => (await _api.rescheduleCall(vkycBookingRequestOf(callAt))).toEntity()),
  );

  Future<Result<T>> _guard<T>(Future<T> Function() operation) => guardResult(operation, errorReporter: errorReporter);

  /// The server rejects a call time that has passed with
  /// `fieldErrors.vkycSlotAt`: that is [VkycTimeInPast].
  static Result<OnboardingProgress> _callTimeChecked(Result<OnboardingProgress> result) => switch (result) {
    Failure(failure: ValidationFailure(:final fieldErrors)) when fieldErrors.containsKey(CaretakerErrorCodes.vkycSlotAtField) => const Failure(VkycTimeInPast()),
    _ => result,
  };
}
