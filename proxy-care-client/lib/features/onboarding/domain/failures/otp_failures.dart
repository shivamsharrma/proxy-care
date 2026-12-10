import 'package:proxy_care_client/core/error/failure/failure.dart';

/// Why sending or checking a one-time code failed.
enum OtpFailureReason {
  /// The code is wrong or no longer valid.
  invalidCode,

  /// Too many requests; try again later.
  rateLimited,

  /// The device could not reach the sign-in service.
  network,

  /// The sign-in service failed.
  service;

  /// Why [failure] happened: its own reason for an [OtpFailure], otherwise [service].
  static OtpFailureReason of(AppFailure failure) => failure is OtpFailure ? failure.reason : service;
}

/// Sending or checking a one-time code failed for [reason].
final class OtpFailure extends DomainFailure {
  const OtpFailure(this.reason) : super('One-time code failed');

  /// Why it failed.
  final OtpFailureReason reason;
}
