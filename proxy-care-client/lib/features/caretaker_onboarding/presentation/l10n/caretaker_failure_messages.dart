import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/core/l10n/error_messages.dart';
import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';

/// The words the caretaker screens show for a failed call.
extension CaretakerFailureMessages on AppLocalizations {
  /// The message for a failed save: "No internet connection…" when
  /// offline, the general message otherwise.
  String? caretakerSaveFailure(AppFailure failure) => failure is NetworkFailure && !failure.isTimeout ? caretakerErrorNoInternet : failureMessage(failure);
}
