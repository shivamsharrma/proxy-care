import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/caretaker_dto.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/caretaker_request_dtos.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/onboarding_progress_dto.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/payout_dtos.dart';

part 'caretaker_api.g.dart';

/// `/caretakers/me…`: the caller's caretaker account.
@RestApi()
abstract class CaretakerApi {
  /// Creates the API over [dio].
  factory CaretakerApi(Dio dio, {ParseErrorLogger? errorLogger}) = _CaretakerApi;

  /// The saved details; 404 `CARETAKER_NOT_FOUND`.
  @GET('/caretakers/me')
  Future<CaretakerDto> fetchMine();

  /// The KYC onboarding progress.
  @GET('/caretakers/me/onboarding')
  Future<OnboardingProgressDto> fetchOnboardingProgress();

  /// Saves C2; 409 `EMAIL_ALREADY_IN_USE` or `KYC_STEP_LOCKED`.
  @PUT('/caretakers/me/basic-information')
  Future<OnboardingProgressDto> saveBasicInformation(@Body() SaveBasicInformationRequestDto request);

  /// Saves the photo and books the call; 400 `PHOTO_PATH_NOT_OWNED` or
  /// `fieldErrors.vkycSlotAt`; 409 `KYC_STEP_LOCKED`.
  @PUT('/caretakers/me/identity-check')
  Future<OnboardingProgressDto> saveIdentityCheck(@Body() SaveIdentityCheckRequestDto request);

  /// Moves the call; 400 `fieldErrors.vkycSlotAt`; 409 `KYC_STEP_LOCKED`.
  @PUT('/caretakers/me/vkyc-booking')
  Future<OnboardingProgressDto> rescheduleCall(@Body() VkycBookingRequestDto request);

  /// Submits the payout account; 404 `IFSC_NOT_FOUND`; 409
  /// `KYC_STEP_LOCKED`.
  @PUT('/caretakers/me/payout-account')
  Future<PayoutAccountDto> savePayoutAccount(@Body() SavePayoutAccountRequestDto request);

  /// The latest payout account; 404 `PAYOUT_ACCOUNT_NOT_FOUND`.
  @GET('/caretakers/me/payout-account')
  Future<PayoutAccountDto> fetchPayoutAccount();
}
