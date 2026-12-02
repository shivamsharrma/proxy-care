import '../../../../core/auth/phone_otp_exception.dart';
import '../../../../core/auth/phone_otp_sign_in.dart';
import '../../../../shared/models/indian_mobile_number.dart';
import '../../../../shared/models/result.dart';
import '../../domain/failures/otp_failures.dart';
import '../../domain/repositories/phone_sign_in_repository.dart';

/// [PhoneSignInRepository] over the identity provider's SMS codes. The
/// phone number and code are passed on only; they are never logged.
final class PhoneSignInRepositoryImpl implements PhoneSignInRepository {
  /// Creates the repository over [signIn].
  const PhoneSignInRepositoryImpl(this.signIn);

  /// The identity provider's one-time-code sign-in.
  final PhoneOtpSignIn signIn;

  @override
  Future<Result<void>> requestCode(IndianMobileNumber phone) => _guard(() => signIn.requestOtp(phone.e164));

  @override
  Future<Result<void>> verifyCode(IndianMobileNumber phone, String code) => _guard(
    () => signIn.verifyOtp(e164Phone: phone.e164, code: code),
  );

  static Future<Result<void>> _guard(Future<void> Function() action) async {
    try {
      await action();
      return const Success(null);
    } on PhoneOtpException catch (error) {
      return Failure(OtpFailure(_reasonOf(error.kind)));
    }
  }

  static OtpFailureReason _reasonOf(PhoneOtpFailureKind kind) => switch (kind) {
    PhoneOtpFailureKind.invalidCode => OtpFailureReason.invalidCode,
    PhoneOtpFailureKind.rateLimited => OtpFailureReason.rateLimited,
    PhoneOtpFailureKind.network => OtpFailureReason.network,
    PhoneOtpFailureKind.server => OtpFailureReason.service,
  };
}
