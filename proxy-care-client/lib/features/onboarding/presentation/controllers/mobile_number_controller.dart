import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/shared/models/indian_mobile_number.dart';
import 'package:proxy_care_client/shared/models/result.dart';
import 'package:proxy_care_client/features/onboarding/domain/failures/otp_failures.dart';
import 'package:proxy_care_client/features/onboarding/onboarding_providers.dart';
import 'package:proxy_care_client/features/onboarding/presentation/controllers/pending_sign_in_controller.dart';

/// What the Mobile number screen (02) shows.
final class MobileNumberState {
  /// Creates the state.
  const MobileNumberState({
    this.digits = '',
    this.isInvalid = false,
    this.isSending = false,
    this.failure,
  });

  /// The digits entered (at most 10).
  final String digits;

  /// Whether to show "Enter a valid 10-digit mobile number".
  final bool isInvalid;

  /// Whether a code is being sent.
  final bool isSending;

  /// Why the last send failed, or null.
  final OtpFailureReason? failure;

  /// Send OTP is enabled: 10 digits and not already sending.
  bool get canSend => digits.length == IndianMobileNumber.length && !isSending;
}

/// The Mobile number screen's state.
final mobileNumberControllerProvider = NotifierProvider.autoDispose<MobileNumberController, MobileNumberState>(
  MobileNumberController.new,
);

/// Validates the number and sends the code, once per tap.
final class MobileNumberController extends Notifier<MobileNumberState> {
  @override
  MobileNumberState build() => MobileNumberState(digits: ref.read(pendingSignInProvider)?.phone.digits ?? '');

  /// The field changed; any error is cleared.
  void edit(String digits) => state = MobileNumberState(digits: digits);

  /// Sends a code to the entered number. True when it was sent and the
  /// screen should move on to Verify OTP.
  Future<bool> sendCode() async {
    if (!state.canSend) return false;
    final phone = IndianMobileNumber.tryParse(state.digits);
    if (phone == null) {
      state = MobileNumberState(digits: state.digits, isInvalid: true);
      return false;
    }
    state = MobileNumberState(digits: state.digits, isSending: true);
    final result = await ref.read(phoneSignInRepositoryProvider).requestCode(phone);
    if (!ref.mounted) return false;
    if (result case Failure(:final failure)) {
      state = MobileNumberState(digits: state.digits, failure: _reasonOf(failure));
      return false;
    }
    ref.read(pendingSignInProvider.notifier).codeSent(phone);
    state = MobileNumberState(digits: state.digits);
    return true;
  }

  static OtpFailureReason _reasonOf(AppFailure failure) => failure is OtpFailure ? failure.reason : OtpFailureReason.service;
}
