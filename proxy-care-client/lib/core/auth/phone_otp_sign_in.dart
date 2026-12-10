import 'phone_otp_exception.dart';

/// Signs in with a one-time code sent by SMS. A successful [verifyOtp]
/// starts a session, which `AuthenticationSession` then reports as
/// `Authenticated`.
///
/// Phone numbers and codes are PII: implementations never log them.
abstract interface class PhoneOtpSignIn {
  /// Sends a code to [e164Phone] (`+91…`). Throws [PhoneOtpException].
  Future<void> requestOtp(String e164Phone);

  /// Checks [code] for [e164Phone] and starts the session. Throws
  /// [PhoneOtpException].
  Future<void> verifyOtp({required String e164Phone, required String code});
}

/// Used when sign-in is not configured (development build without
/// Supabase): every request fails as a server error.
final class UnconfiguredPhoneOtpSignIn implements PhoneOtpSignIn {
  /// Creates the unconfigured sign-in.
  const UnconfiguredPhoneOtpSignIn();

  @override
  Future<void> requestOtp(String e164Phone) async => throw const PhoneOtpException(PhoneOtpFailureKind.server);

  @override
  Future<void> verifyOtp({required String e164Phone, required String code}) async => throw const PhoneOtpException(PhoneOtpFailureKind.server);
}
