import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:proxy_care_client/core/di/lifecycle_providers.dart';
import 'package:proxy_care_client/core/di/platform_providers.dart';
import 'package:proxy_care_client/core/lifecycle/app_lifecycle.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/onboarding/domain/failures/otp_failures.dart';
import 'package:proxy_care_client/features/onboarding/providers/onboarding_providers.dart';
import 'package:proxy_care_client/features/onboarding/presentation/controllers/pending_sign_in_controller.dart';

/// What the Verify OTP screen (03) shows.
final class VerifyOtpState {
  const VerifyOtpState({
    required this.secondsUntilResend,
    this.code = '',
    this.isVerifying = false,
    this.isResending = false,
    this.verifyFailure,
    this.resendFailure,
  });

  /// The digits entered (at most 6).
  final String code;

  /// Whole seconds until "Resend SMS" is available; 0 when it is.
  final int secondsUntilResend;

  /// Whether the code is being checked.
  final bool isVerifying;

  /// Whether a new code is being sent.
  final bool isResending;

  /// Why the last verification failed, or null.
  final OtpFailureReason? verifyFailure;

  /// Why the last resend failed, or null.
  final OtpFailureReason? resendFailure;

  /// The number of digits in a code.
  static const codeLength = 6;

  /// Verify is enabled: all six digits and not already checking.
  bool get canVerify => code.length == codeLength && !isVerifying;

  /// Resend SMS is enabled: the countdown has ended and nothing is in
  /// flight.
  bool get canResend => secondsUntilResend == 0 && !isResending && !isVerifying;

  /// Whether the cells show the wrong-code error.
  bool get isWrongCode => verifyFailure == OtpFailureReason.invalidCode;

  VerifyOtpState _copy({
    String? code,
    int? secondsUntilResend,
    bool? isVerifying,
    bool? isResending,
    OtpFailureReason? verifyFailure,
    OtpFailureReason? resendFailure,
  }) => VerifyOtpState(
    code: code ?? this.code,
    secondsUntilResend: secondsUntilResend ?? this.secondsUntilResend,
    isVerifying: isVerifying ?? this.isVerifying,
    isResending: isResending ?? this.isResending,
    verifyFailure: verifyFailure,
    resendFailure: resendFailure,
  );
}

/// The Verify OTP screen's state.
final verifyOtpControllerProvider = NotifierProvider.autoDispose<VerifyOtpController, VerifyOtpState>(
  VerifyOtpController.new,
);

/// Checks the code once per tap and runs the resend countdown. The
/// countdown is computed from the stored end time and the clock, so it is
/// right after the app returns from the background.
final class VerifyOtpController extends Notifier<VerifyOtpState> {
  @override
  VerifyOtpState build() {
    final resendCountdownTicker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    ref.onDispose(resendCountdownTicker.cancel);
    ref.listen(appLifecyclePhaseProvider, (_, appLifecyclePhase) {
      if (appLifecyclePhase == AppLifecyclePhase.foreground) _tick();
    });
    return VerifyOtpState(secondsUntilResend: _secondsUntilResend());
  }

  /// The code changed; any verification error is cleared.
  void edit(String code) => state = state._copy(code: code);

  /// Checks the entered code. On success the session starts and the
  /// router moves on, so the screen keeps its loading state.
  Future<void> verify() async {
    final pendingSignIn = ref.read(pendingSignInProvider);
    if (!state.canVerify || pendingSignIn == null) return;
    state = state._copy(isVerifying: true);
    final verifyOtpResult = await ref.read(phoneSignInRepositoryProvider).verifyOtp(pendingSignIn.phone, state.code);
    if (!ref.mounted) return;
    if (verifyOtpResult case Failure(:final failure)) {
      state = state._copy(isVerifying: false, verifyFailure: OtpFailureReason.of(failure));
    }
  }

  /// Sends a new code. True when it was sent: the code is cleared and the
  /// countdown restarts.
  Future<bool> resend() async {
    final pendingSignIn = ref.read(pendingSignInProvider);
    if (!state.canResend || pendingSignIn == null) return false;
    state = state._copy(isResending: true);
    final requestOtpResult = await ref.read(phoneSignInRepositoryProvider).requestOtp(pendingSignIn.phone);
    if (!ref.mounted) return false;
    if (requestOtpResult case Failure(:final failure)) {
      state = state._copy(isResending: false, resendFailure: OtpFailureReason.of(failure));
      return false;
    }
    ref.read(pendingSignInProvider.notifier).codeSent(pendingSignIn.phone);
    state = VerifyOtpState(secondsUntilResend: _secondsUntilResend());
    return true;
  }

  void _tick() {
    final secondsLeft = _secondsUntilResend();
    if (secondsLeft != state.secondsUntilResend) {
      state = state._copy(
        secondsUntilResend: secondsLeft,
        verifyFailure: state.verifyFailure,
        resendFailure: state.resendFailure,
      );
    }
  }

  int _secondsUntilResend() {
    final pendingSignIn = ref.read(pendingSignInProvider);
    if (pendingSignIn == null) return 0;
    final timeUntilResend = pendingSignIn.resendAvailableAt.difference(ref.read(clockProvider)());
    return timeUntilResend <= Duration.zero ? 0 : (timeUntilResend.inMilliseconds / Duration.millisecondsPerSecond).ceil();
  }
}
