import '../error/failure/failure.dart';
import '../error/failure/failure_category.dart';
import 'generated/app_localizations.dart';

/// User-facing error messages, from localization resources only.
///
/// Raw backend messages, exception text and stack traces are never shown:
/// the message depends only on the failure's [FailureCategory]. Adding a
/// language means adding an ARB file; this code does not change.
extension ErrorMessages on AppLocalizations {
  /// The localized message for [failureCategory].
  String errorMessage(FailureCategory failureCategory) => switch (failureCategory) {
    FailureCategory.network => errorNetwork,
    FailureCategory.timeout => errorTimeout,
    FailureCategory.unauthenticated => errorUnauthenticated,
    FailureCategory.forbidden => errorForbidden,
    FailureCategory.notFound => errorNotFound,
    FailureCategory.validation => errorValidation,
    FailureCategory.conflict => errorConflict,
    FailureCategory.businessRule => errorBusinessRule,
    FailureCategory.rateLimited => errorRateLimited,
    FailureCategory.server => errorServer,
    FailureCategory.serviceUnavailable => errorServiceUnavailable,
    FailureCategory.unknown => errorUnknown,
  };

  /// The message to show for [failure], or null when there is nothing to
  /// show (a cancelled operation).
  String? failureMessage(AppFailure failure) {
    final failureCategory = FailureCategory.of(failure);
    return failureCategory == null ? null : errorMessage(failureCategory);
  }

  /// The message to show under [field] when [failure] rejected it, or null
  /// when the field is fine. Pass it to `PcTextField.error`.
  ///
  /// Always the localized validation message: the backend's field messages
  /// are not localized and are never shown.
  String? fieldErrorMessage(AppFailure? failure, String field) => failure is ValidationFailure && failure.hasErrorFor(field) ? errorValidation : null;
}
