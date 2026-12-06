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
  service,
}

/// Sending or checking a one-time code failed for [reason].
final class OtpFailure extends DomainFailure {
  /// Creates the failure.
  const OtpFailure(this.reason) : super('One-time code failed');

  /// Why it failed.
  final OtpFailureReason reason;
}
