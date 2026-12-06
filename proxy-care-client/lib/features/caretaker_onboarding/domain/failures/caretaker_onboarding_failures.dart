import 'package:proxy_care_client/core/error/failure/failure.dart';

/// The backend codes of `/caretakers/me…` and `/ifsc` the app reacts to.
/// Not in `BackendErrorCode`, whose test pins it to the generic codes, so
/// they are compared as the raw `AppFailure.code` (as in `family`).
abstract final class CaretakerErrorCodes {
  /// 409: another caretaker already uses the email.
  static const emailAlreadyInUse = 'EMAIL_ALREADY_IN_USE';

  /// 409: the step cannot be changed now (submitted, decided, or a bank
  /// check is pending).
  static const kycStepLocked = 'KYC_STEP_LOCKED';

  /// 404: no bank branch has this IFSC.
  static const ifscNotFound = 'IFSC_NOT_FOUND';

  /// 404: no payout account submitted yet.
  static const payoutAccountNotFound = 'PAYOUT_ACCOUNT_NOT_FOUND';

  /// 400: the photo path is not in the caretaker's own folder.
  static const photoPathNotOwned = 'PHOTO_PATH_NOT_OWNED';

  /// The `fieldErrors` key of a rejected video KYC call time.
  static const vkycSlotAtField = 'vkycSlotAt';
}

/// The chosen video KYC call time has passed.
final class VkycTimeInPast extends DomainFailure {
  /// Creates the failure.
  const VkycTimeInPast() : super('The video KYC call time has passed');
}

/// The profile photo could not be uploaded.
final class PhotoUploadFailed extends DomainFailure {
  /// Creates the failure; [isNetwork] when the device was offline.
  const PhotoUploadFailed({this.isNetwork = false}) : super('Profile photo upload failed');

  /// Whether the device could not reach the storage service.
  final bool isNetwork;
}
