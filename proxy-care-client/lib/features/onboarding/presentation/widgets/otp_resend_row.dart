import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/pc_theme.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_typography.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/onboarding/presentation/controllers/verify_otp_controller.dart';

/// The countdown while a new code is not yet allowed, and Resend SMS.
class OtpResendRow extends StatelessWidget {
  const OtpResendRow({super.key, required this.verifyOtpState, required this.onResend});

  final VerifyOtpState verifyOtpState;
  final Future<void> Function() onResend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final secondsUntilResend = verifyOtpState.secondsUntilResend;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: PcSpacing.space2,
      children: [
        if (secondsUntilResend > 0)
          Semantics(
            liveRegion: false,
            child: Text(
              l10n.verifyOtpResendIn(_minutesSeconds(secondsUntilResend)),
              style: PcTypeScale.bodyMd.copyWith(color: context.pc.colors.textMuted),
            ),
          ),
        Semantics(
          identifier: 'verifyOtp.resend',
          child: PcButton(
            label: l10n.verifyOtpResendSms,
            variant: PcButtonVariant.text,
            size: PcButtonSize.sm,
            loading: verifyOtpState.isResending,
            onPressed: verifyOtpState.canResend ? onResend : null,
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
