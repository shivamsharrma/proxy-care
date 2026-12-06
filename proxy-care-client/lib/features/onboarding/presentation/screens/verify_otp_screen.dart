import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/di/platform_providers.dart';
import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/platform/app_platform.dart';
import 'package:proxy_care_client/core/theme/pc_theme.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_colors.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_typography.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/onboarding/domain/failures/otp_failures.dart';
import 'package:proxy_care_client/features/onboarding/onboarding_routes.dart';
import 'package:proxy_care_client/features/onboarding/presentation/controllers/pending_sign_in_controller.dart';
import 'package:proxy_care_client/features/onboarding/presentation/controllers/verify_otp_controller.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_scaffold.dart';

/// 03 Verify OTP (both apps): the masked number, six code cells, the
/// resend countdown, Verify and Change number. Back behaves like Change
/// number. After a successful verification the router moves on (the
/// screen is replaced, so back never returns here).
class VerifyOtpScreen extends ConsumerStatefulWidget {
  /// Creates the screen; [from] is where to resume after sign-in.
  const VerifyOtpScreen({super.key, this.from});

  /// The interrupted location, carried through sign-in.
  final String? from;

  @override
  ConsumerState<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends ConsumerState<VerifyOtpScreen> {
  final TextEditingController _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _changeNumber() => context.go(OnboardingRoutes.locationWithFrom(OnboardingRoutes.mobileNumber, widget.from));

  Future<void> _verify() async {
    await ref.read(verifyOtpControllerProvider.notifier).verify();
  }

  Future<void> _resend() async {
    final sent = await ref.read(verifyOtpControllerProvider.notifier).resend();
    if (!mounted || !sent) return;
    _code.clear();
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
    final pending = ref.watch(pendingSignInProvider);
    if (pending == null) {
      _leaveWhenNothingPending();
      return OnboardingScaffold(title: l10n.verifyOtpTitle, onBack: _changeNumber, body: const SizedBox.shrink());
    }
    final colors = context.pc.colors;
    final state = ref.watch(verifyOtpControllerProvider);
    final failure = _failureMessage(l10n, state);
    return OnboardingScaffold(
      title: l10n.verifyOtpTitle,
      onBack: _changeNumber,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.verifyOtpHeading, style: PcTypeScale.h2.copyWith(color: colors.text)),
          const SizedBox(height: PcSpacing.space2),
          Text(
            l10n.verifyOtpSentTo(pending.phone.masked),
            style: PcTypeScale.bodyLg.copyWith(color: colors.textMuted),
          ),
          const SizedBox(height: PcSpacing.space6),
          Semantics(
            identifier: 'verifyOtp.code',
            child: PcOtpInput(
              controller: _code,
              autofocus: true,
              autofillHints: _autofillHints(ref.watch(appPlatformProvider)),
              error: state.isWrongCode ? l10n.verifyOtpWrongCode : null,
              onChanged: ref.read(verifyOtpControllerProvider.notifier).edit,
            ),
          ),
          const SizedBox(height: PcSpacing.space4),
          _ResendRow(state: state, onResend: _resend),
          if (failure != null) ...[
            const SizedBox(height: PcSpacing.space4),
            PcBanner.note(
              message: failure,
              tone: PcTone.error,
              icon: const Icon(Icons.error_outline),
              live: true,
            ),
          ],
        ],
      ),
      actions: [
        Semantics(
          identifier: 'verifyOtp.verify',
          label: state.isVerifying ? l10n.verifyOtpVerifying : null,
          liveRegion: state.isVerifying,
          child: PcButton(
            label: state.isVerifying ? l10n.verifyOtpVerifying : l10n.verifyOtpVerify,
            fullWidth: true,
            loading: state.isVerifying,
            onPressed: state.canVerify ? _verify : null,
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
  static Iterable<String> _autofillHints(AppPlatform platform) => platform == AppPlatform.ios ? const [AutofillHints.oneTimeCode] : const [];

  /// The banner message for a failed verification (other than a wrong
  /// code, shown under the cells) or a failed resend.
  static String? _failureMessage(AppLocalizations l10n, VerifyOtpState state) {
    final verify = state.verifyFailure;
    if (verify != null && verify != OtpFailureReason.invalidCode) {
      return switch (verify) {
        OtpFailureReason.network => l10n.verifyOtpErrorNoInternet,
        OtpFailureReason.rateLimited => l10n.verifyOtpErrorRateLimited,
        OtpFailureReason.invalidCode || OtpFailureReason.service => l10n.verifyOtpErrorFailed,
      };
    }
    final resend = state.resendFailure;
    if (resend == null) return null;
    return switch (resend) {
      OtpFailureReason.network => l10n.verifyOtpErrorNoInternet,
      OtpFailureReason.rateLimited => l10n.verifyOtpErrorRateLimited,
      OtpFailureReason.invalidCode || OtpFailureReason.service => l10n.verifyOtpErrorResendFailed,
    };
  }
}

/// The countdown while a new code is not yet allowed, and Resend SMS.
class _ResendRow extends StatelessWidget {
  const _ResendRow({required this.state, required this.onResend});

  final VerifyOtpState state;
  final Future<void> Function() onResend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final seconds = state.secondsUntilResend;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: PcSpacing.space2,
      children: [
        if (seconds > 0)
          Semantics(
            liveRegion: false,
            child: Text(
              l10n.verifyOtpResendIn(_minutesSeconds(seconds)),
              style: PcTypeScale.bodyMd.copyWith(color: context.pc.colors.textMuted),
            ),
          ),
        Semantics(
          identifier: 'verifyOtp.resend',
          child: PcButton(
            label: l10n.verifyOtpResendSms,
            variant: PcButtonVariant.text,
            size: PcButtonSize.sm,
            loading: state.isResending,
            onPressed: state.canResend ? onResend : null,
          ),
        ),
      ],
    );
  }

  /// `mm:ss`, for example `00:30`.
  static String _minutesSeconds(int seconds) {
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${twoDigits(seconds ~/ 60)}:${twoDigits(seconds % 60)}';
  }
}
