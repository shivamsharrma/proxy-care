import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/features/onboarding/domain/failures/otp_failures.dart';

/// The words for each way sending, verifying or resending a code fails.
extension OtpFailureMessages on AppLocalizations {
  String sendOtpFailureMessage(OtpFailureReason otpFailureReason) => switch (otpFailureReason) {
    OtpFailureReason.network => mobileNumberErrorNoInternet,
    OtpFailureReason.rateLimited => mobileNumberErrorRateLimited,
    OtpFailureReason.invalidCode || OtpFailureReason.service => mobileNumberErrorSendFailed,
  };

  String verifyOtpFailureMessage(OtpFailureReason otpFailureReason) => switch (otpFailureReason) {
    OtpFailureReason.network => verifyOtpErrorNoInternet,
    OtpFailureReason.rateLimited => verifyOtpErrorRateLimited,
    OtpFailureReason.invalidCode || OtpFailureReason.service => verifyOtpErrorFailed,
  };

  String resendOtpFailureMessage(OtpFailureReason otpFailureReason) => switch (otpFailureReason) {
    OtpFailureReason.network => verifyOtpErrorNoInternet,
    OtpFailureReason.rateLimited => verifyOtpErrorRateLimited,
    OtpFailureReason.invalidCode || OtpFailureReason.service => verifyOtpErrorResendFailed,
  };
}
