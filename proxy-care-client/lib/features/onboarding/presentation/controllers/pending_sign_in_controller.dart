import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:proxy_care_client/core/auth/authentication_state.dart';
import 'package:proxy_care_client/core/di/auth_providers.dart';
import 'package:proxy_care_client/core/di/platform_providers.dart';
import 'package:proxy_care_client/shared/models/indian_mobile_number.dart';

/// A sign-in waiting for its code: the number the code went to and when a
/// new code may be requested. Kept in memory only, never in a route,
/// storage or logs.
final class PendingSignIn {
  /// Creates the pending sign-in.
  const PendingSignIn({required this.phone, required this.resendAvailableAt});

  /// The number the code was sent to.
  final IndianMobileNumber phone;

  /// When "Resend SMS" becomes available.
  final DateTime resendAvailableAt;
}

/// The sign-in waiting for its code, or null. Survives moving between
/// Mobile number and Verify OTP (Change number keeps the number); cleared
/// once signed in.
final pendingSignInProvider = NotifierProvider<PendingSignInController, PendingSignIn?>(
  PendingSignInController.new,
);

/// Records sent codes and forgets the number once the session starts.
final class PendingSignInController extends Notifier<PendingSignIn?> {
  /// How long after a code is sent a new one may be requested (OQ-11).
  static const resendDelay = Duration(seconds: 30);

  @override
  PendingSignIn? build() {
    ref.listen(authenticationStateProvider, (_, next) {
      if (next is Authenticated) state = null;
    });
    return null;
  }

  /// A code was just sent to [phone]; the resend countdown restarts.
  void codeSent(IndianMobileNumber phone) {
    final now = ref.read(clockProvider)();
    state = PendingSignIn(phone: phone, resendAvailableAt: now.add(resendDelay));
  }
}
