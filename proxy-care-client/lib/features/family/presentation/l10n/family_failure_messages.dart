import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/core/l10n/error_messages.dart';
import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';

/// The words the family screens show for a failed call.
extension FamilyFailureMessages on AppLocalizations {
  /// The message for a failed save: the spec's "No internet connection…"
  /// when offline, the general message otherwise.
  String? saveFailureMessage(AppFailure failure) => failure is NetworkFailure && !failure.isTimeout ? familyErrorNoInternet : failureMessage(failure);
}
