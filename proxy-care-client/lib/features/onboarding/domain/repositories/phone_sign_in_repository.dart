import 'package:proxy_care_client/shared/models/indian_mobile_number.dart';
import 'package:proxy_care_client/shared/models/result.dart';

/// Signs in with a one-time code sent by SMS. Failures are `OtpFailure`s.
abstract interface class PhoneSignInRepository {
  /// Sends a code to [phone].
  Future<Result<void>> requestOtp(IndianMobileNumber phone);

  /// Checks [code] for [phone]; on success the session starts.
  Future<Result<void>> verifyOtp(IndianMobileNumber phone, String code);
}
