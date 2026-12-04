/// Why a phone one-time-code request or verification failed.
enum PhoneOtpFailureKind {
  /// The code is wrong or no longer valid.
  invalidCode,

  /// The identity provider refused because of too many requests.
  rateLimited,

  /// The identity provider could not be reached.
  network,

  /// The identity provider failed, or sign-in is not configured.
  server,
}

/// A phone one-time-code operation failed. Never carries the phone number
/// or the code.
final class PhoneOtpException implements Exception {
  /// Creates an exception of [kind]; [cause] is the provider's error, for
  /// logs only.
  const PhoneOtpException(this.kind, {this.cause});

  /// What went wrong.
  final PhoneOtpFailureKind kind;

  /// The provider's error. Its text names no phone number or code.
  final Object? cause;

  @override
  String toString() => 'PhoneOtpException(${kind.name})';
}
