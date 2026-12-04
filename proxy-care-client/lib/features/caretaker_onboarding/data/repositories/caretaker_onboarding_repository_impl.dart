import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/error_reporter.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/repository_guard.dart';
import '../../../../shared/models/result.dart';
import '../../domain/entities/basic_information.dart';
import '../../domain/entities/caretaker_details.dart';
import '../../domain/entities/onboarding_progress.dart';
import '../../domain/entities/uploaded_photo.dart';
import '../../domain/failures/caretaker_onboarding_failures.dart';
import '../../domain/repositories/caretaker_onboarding_repository.dart';
import '../datasources/caretaker_api.dart';
import '../mappers/caretaker_mappers.dart';
import '../mappers/onboarding_progress_mapper.dart';

/// [CaretakerOnboardingRepository] over `/caretakers/me…`.
final class CaretakerOnboardingRepositoryImpl implements CaretakerOnboardingRepository {
  /// Creates the repository.
  const CaretakerOnboardingRepositoryImpl(this._api, {required this.mapper, this.reporter});

  final CaretakerApi _api;

  /// Maps transport errors.
  final ErrorMapper mapper;

  /// Receives unexpected failures.
  final ErrorReporter? reporter;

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

  Future<Result<T>> _guard<T>(Future<T> Function() operation) => guardResult(operation, mapper: mapper, reporter: reporter);

  /// The server rejects a call time that has passed with
  /// `fieldErrors.vkycSlotAt`: that is [VkycTimeInPast].
  static Result<OnboardingProgress> _callTimeChecked(Result<OnboardingProgress> result) => switch (result) {
    Failure(failure: ValidationFailure(:final invalidFields)) when invalidFields.contains(CaretakerErrorCodes.vkycSlotAtField) => const Failure(VkycTimeInPast()),
    _ => result,
  };
}
