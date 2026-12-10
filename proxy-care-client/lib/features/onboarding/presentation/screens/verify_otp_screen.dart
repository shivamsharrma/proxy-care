import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/di/platform_providers.dart';
import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/platform/app_platform.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/onboarding/domain/failures/otp_failures.dart';
import 'package:proxy_care_client/features/onboarding/routes/onboarding_routes.dart';
import 'package:proxy_care_client/features/onboarding/presentation/controllers/pending_sign_in_controller.dart';
import 'package:proxy_care_client/features/onboarding/presentation/controllers/verify_otp_controller.dart';
import 'package:proxy_care_client/features/onboarding/presentation/l10n/otp_failure_messages.dart';
import 'package:proxy_care_client/shared/widgets/failure_banner.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/otp_resend_row.dart';
import 'package:proxy_care_client/shared/widgets/screen_heading.dart';

/// 03 Verify OTP (both apps): the masked number, six code cells, the
/// resend countdown, Verify and Change number. Back behaves like Change
/// number. After a successful verification the router moves on (the
/// screen is replaced, so back never returns here).
class VerifyOtpScreen extends ConsumerStatefulWidget {
  const VerifyOtpScreen({super.key, this.from});

  /// The interrupted location, carried through sign-in.
  final String? from;

  @override
  ConsumerState<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends ConsumerState<VerifyOtpScreen> {
  final TextEditingController _otpCodeController = TextEditingController();

  @override
  void dispose() {
    _otpCodeController.dispose();
    super.dispose();
  }

  void _changeNumber() => context.go(OnboardingRoutes.locationWithFrom(OnboardingRoutes.mobileNumber, widget.from));

  Future<void> _verify() async {
    await ref.read(verifyOtpControllerProvider.notifier).verify();
  }

  Future<void> _resend() async {
    final isCodeResent = await ref.read(verifyOtpControllerProvider.notifier).resend();
    if (!mounted || !isCodeResent) return;
    _otpCodeController.clear();
    showPcSnackBar(context, AppLocalizations.of(context).verifyOtpNewCodeSent);
  }

  /// Without a code waiting (opened directly, or after the app was
  /// restarted) there is nothing to verify: go back to Mobile number.
  void _leaveWhenNothingPending() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _changeNumber();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pendingSignIn = ref.watch(pendingSignInProvider);
    if (pendingSignIn == null) {
      _leaveWhenNothingPending();
      return OnboardingScaffold(title: l10n.verifyOtpTitle, onBack: _changeNumber, body: const SizedBox.shrink());
    }
    final verifyOtpState = ref.watch(verifyOtpControllerProvider);
    final failureMessage = _failureMessage(l10n, verifyOtpState);
    return OnboardingScaffold(
      title: l10n.verifyOtpTitle,
      onBack: _changeNumber,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ScreenHeading(heading: l10n.verifyOtpHeading, description: l10n.verifyOtpSentTo(pendingSignIn.phone.masked)),
          const SizedBox(height: PcSpacing.space6),
          Semantics(
            identifier: 'verifyOtp.code',
            child: PcOtpInput(
              controller: _otpCodeController,
              autofocus: true,
              autofillHints: _autofillHints(ref.watch(appPlatformProvider)),
              error: verifyOtpState.isWrongCode ? l10n.verifyOtpWrongCode : null,
              onChanged: ref.read(verifyOtpControllerProvider.notifier).edit,
            ),
          ),
          const SizedBox(height: PcSpacing.space4),
          OtpResendRow(verifyOtpState: verifyOtpState, onResend: _resend),
          if (failureMessage != null) ...[
            const SizedBox(height: PcSpacing.space4),
            FailureBanner(message: failureMessage),
          ],
        ],
      ),
      actions: [
        Semantics(
          identifier: 'verifyOtp.verify',
          label: verifyOtpState.isVerifying ? l10n.verifyOtpVerifying : null,
          liveRegion: verifyOtpState.isVerifying,
          child: PcButton(
            label: verifyOtpState.isVerifying ? l10n.verifyOtpVerifying : l10n.verifyOtpVerify,
            fullWidth: true,
            loading: verifyOtpState.isVerifying,
            onPressed: verifyOtpState.canVerify ? _verify : null,
          ),
        ),
        Semantics(
          identifier: 'verifyOtp.changeNumber',
          child: PcButton(
            label: l10n.verifyOtpChangeNumber,
            variant: PcButtonVariant.text,
            size: PcButtonSize.md,
            fullWidth: true,
            onPressed: _changeNumber,
          ),
        ),
      ],
    );
  }

  /// SMS autofill is offered on iOS only (the `one-time-code` hint); the
  /// MVP has no Android SMS Retriever.
  static Iterable<String> _autofillHints(AppPlatform appPlatform) => appPlatform == AppPlatform.ios ? const [AutofillHints.oneTimeCode] : const [];

  /// The banner message for a failed verification (other than a wrong
  /// code, shown under the cells) or a failed resend.
  static String? _failureMessage(AppLocalizations l10n, VerifyOtpState verifyOtpState) {
    final verifyFailure = verifyOtpState.verifyFailure;
    if (verifyFailure != null && verifyFailure != OtpFailureReason.invalidCode) return l10n.verifyOtpFailureMessage(verifyFailure);
    final resendFailure = verifyOtpState.resendFailure;
    return resendFailure == null ? null : l10n.resendOtpFailureMessage(resendFailure);
  }
}
