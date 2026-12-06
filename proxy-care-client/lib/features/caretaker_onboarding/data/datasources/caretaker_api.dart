import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/request/save_basic_information_request.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/request/save_identity_check_request.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/request/save_payout_account_request.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/request/vkyc_booking_request.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/response/caretaker_response.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/response/onboarding_progress_response.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/response/payout_account_response.dart';

part '../../../../generated/features/caretaker_onboarding/data/datasources/caretaker_api.g.dart';

/// `/caretakers/me…`: the caller's caretaker account.
@RestApi()
abstract class CaretakerApi {
  factory CaretakerApi(Dio dio, {required ParseErrorLogger errorLogger}) = _CaretakerApi;

  /// The saved details; 404 `CARETAKER_NOT_FOUND`.
  @GET('/caretakers/me')
  Future<CaretakerResponse> fetchCaretakerDetails();

  /// The KYC onboarding progress.
  @GET('/caretakers/me/onboarding')
  Future<OnboardingProgressResponse> fetchOnboardingProgress();

  /// Saves C2; 409 `EMAIL_ALREADY_IN_USE` or `KYC_STEP_LOCKED`.
  @PUT('/caretakers/me/basic-information')
  Future<OnboardingProgressResponse> saveBasicInformation(@Body() SaveBasicInformationRequest saveBasicInformationRequest);

  /// Saves the photo and books the call; 400 `PHOTO_PATH_NOT_OWNED` or
  /// `fieldErrors.vkycSlotAt`; 409 `KYC_STEP_LOCKED`.
  @PUT('/caretakers/me/identity-check')
  Future<OnboardingProgressResponse> saveIdentityCheck(@Body() SaveIdentityCheckRequest saveIdentityCheckRequest);

  /// Moves the call; 400 `fieldErrors.vkycSlotAt`; 409 `KYC_STEP_LOCKED`.
  @PUT('/caretakers/me/vkyc-booking')
  Future<OnboardingProgressResponse> rescheduleCall(@Body() VkycBookingRequest vkycBookingRequest);

  /// Submits the payout account; 404 `IFSC_NOT_FOUND`; 409
  /// `KYC_STEP_LOCKED`.
  @PUT('/caretakers/me/payout-account')
  Future<PayoutAccountResponse> savePayoutAccount(@Body() SavePayoutAccountRequest savePayoutAccountRequest);

  /// The latest payout account; 404 `PAYOUT_ACCOUNT_NOT_FOUND`.
  @GET('/caretakers/me/payout-account')
  Future<PayoutAccountResponse> fetchPayoutAccount();
}
