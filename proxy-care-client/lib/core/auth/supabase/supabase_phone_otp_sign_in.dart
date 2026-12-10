import 'package:supabase_flutter/supabase_flutter.dart';

import '../phone_otp_exception.dart';
import '../phone_otp_sign_in.dart';

/// [PhoneOtpSignIn] over Supabase Auth's SMS one-time codes. The session
/// the SDK starts on success is picked up by `SupabaseAuthenticationSession`.
final class SupabasePhoneOtpSignIn implements PhoneOtpSignIn {
  /// Creates the sign-in over [authClient].
  const SupabasePhoneOtpSignIn(this.authClient);

  /// The Supabase auth client.
  final GoTrueClient authClient;

  @override
  Future<void> requestOtp(String e164Phone) => _guard(
    () => authClient.signInWithOtp(phone: e164Phone),
  );

  @override
  Future<void> verifyOtp({required String e164Phone, required String code}) => _guard(
    () => authClient.verifyOTP(type: OtpType.sms, phone: e164Phone, token: code),
  );

  static Future<void> _guard(Future<Object?> Function() action) async {
    try {
      await action();
    } on AuthException catch (error) {
      throw PhoneOtpException(failureKindOf(error), cause: error);
    } on Exception catch (error) {
      throw PhoneOtpException(PhoneOtpFailureKind.server, cause: error);
    }
  }

  /// The failure kind of a Supabase Auth [error]. Never reads its message.
  static PhoneOtpFailureKind failureKindOf(AuthException error) {
    if (error is AuthRetryableFetchException) return PhoneOtpFailureKind.network;
    if (error.statusCode == '429') return PhoneOtpFailureKind.rateLimited;
    if (_invalidCodeErrors.contains(error.code)) return PhoneOtpFailureKind.invalidCode;
    return PhoneOtpFailureKind.server;
  }

  /// Supabase Auth error codes for a wrong or used-up code.
  static const _invalidCodeErrors = {'otp_expired', 'invalid_credentials'};
}
