import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/pc_theme.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_colors.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_typography.dart';
import 'package:proxy_care_client/shared/models/indian_mobile_number.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/shared/widgets/input_formatters.dart';
import 'package:proxy_care_client/features/onboarding/domain/failures/otp_failures.dart';
import 'package:proxy_care_client/features/onboarding/onboarding_routes.dart';
import 'package:proxy_care_client/features/onboarding/presentation/controllers/mobile_number_controller.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_scaffold.dart';

/// 02 Mobile number (both apps): a fixed +91 and a 10-digit field; Send
/// OTP moves on to Verify OTP. Back returns to Welcome.
class MobileNumberScreen extends ConsumerStatefulWidget {
  /// Creates the screen; [from] is where to resume after sign-in, and
  /// [sessionExpired] says the person was signed out.
  const MobileNumberScreen({super.key, this.from, this.sessionExpired = false});

  /// The interrupted location, carried through sign-in.
  final String? from;

  /// Whether the router sent the person here because the session expired.
  final bool sessionExpired;

  @override
  ConsumerState<MobileNumberScreen> createState() => _MobileNumberScreenState();
}

class _MobileNumberScreenState extends ConsumerState<MobileNumberScreen> {
  late final TextEditingController _digits = TextEditingController(
    text: ref.read(mobileNumberControllerProvider).digits,
  );
  final TextEditingController _countryCode = TextEditingController(text: IndianMobileNumber.countryCode);

  @override
  void dispose() {
    _digits.dispose();
    _countryCode.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final sent = await ref.read(mobileNumberControllerProvider.notifier).sendCode();
    if (!mounted || !sent) return;
    context.go(OnboardingRoutes.locationWithFrom(OnboardingRoutes.verifyOtp, widget.from));
  }

  void _back() => context.go(OnboardingRoutes.locationWithFrom(OnboardingRoutes.welcome, widget.from));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.pc.colors;
    final state = ref.watch(mobileNumberControllerProvider);
    final failure = state.failure;
    return OnboardingScaffold(
      title: l10n.mobileNumberTitle,
      onBack: _back,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.sessionExpired) ...[
            PcBanner.note(message: l10n.mobileNumberSessionExpired, icon: const Icon(Icons.info_outline)),
            const SizedBox(height: PcSpacing.space6),
          ],
          Text(l10n.mobileNumberHeading, style: PcTypeScale.h2.copyWith(color: colors.text)),
          const SizedBox(height: PcSpacing.space2),
          Text(l10n.mobileNumberBody, style: PcTypeScale.bodyLg.copyWith(color: colors.textMuted)),
          const SizedBox(height: PcSpacing.space6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: PcTextField(
                  label: l10n.mobileNumberCountryCodeLabel,
                  controller: _countryCode,
                  readOnly: true,
                ),
              ),
              const SizedBox(width: PcSpacing.space3),
              Expanded(
                flex: 3,
                child: Semantics(
                  identifier: 'mobileNumber.field',
                  child: PcTextField(
                    label: l10n.mobileNumberFieldLabel,
                    controller: _digits,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    inputFormatters: PcInputFormatters.digits(maxLength: IndianMobileNumber.length),
                    autofillHints: const [AutofillHints.telephoneNumberNational],
                    error: state.isInvalid ? l10n.mobileNumberInvalid : null,
                    onChanged: ref.read(mobileNumberControllerProvider.notifier).edit,
                    onSubmitted: (_) async {
                      await _sendCode();
                    },
                  ),
                ),
              ),
            ],
          ),
          if (failure != null) ...[
            const SizedBox(height: PcSpacing.space4),
            PcBanner.note(
              message: _failureMessage(l10n, failure),
              tone: PcTone.error,
              icon: const Icon(Icons.error_outline),
              live: true,
            ),
          ],
        ],
      ),
      actions: [
        Semantics(
          identifier: 'mobileNumber.sendOtp',
          child: PcButton(
            label: l10n.mobileNumberSendOtp,
            fullWidth: true,
            loading: state.isSending,
            onPressed: state.canSend ? _sendCode : null,
          ),
        ),
      ],
    );
  }

  static String _failureMessage(AppLocalizations l10n, OtpFailureReason reason) => switch (reason) {
    OtpFailureReason.network => l10n.mobileNumberErrorNoInternet,
    OtpFailureReason.rateLimited => l10n.mobileNumberErrorRateLimited,
    OtpFailureReason.invalidCode || OtpFailureReason.service => l10n.mobileNumberErrorSendFailed,
  };
}
