/// The backend codes of `/users/me` the app reacts to. Not in
/// `BackendErrorCode`, whose test pins it to the generic codes, so they are
/// compared as the raw `AppFailure.code`.
abstract final class AppUserErrorCodes {
  /// 404: no User profile saved yet.
  static const appUserNotFound = 'APP_USER_NOT_FOUND';

  /// 409: a User profile already exists (a create raced another).
  static const appUserAlreadyExists = 'APP_USER_ALREADY_EXISTS';

  /// 404: an edited patient is not one of the User's.
  static const patientNotFound = 'PATIENT_NOT_FOUND';
}
