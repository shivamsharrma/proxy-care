import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/shared/models/indian_mobile_number.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/onboarding/routes/onboarding_routes.dart';
import 'package:proxy_care_client/features/onboarding/presentation/controllers/mobile_number_controller.dart';
import 'package:proxy_care_client/features/onboarding/presentation/l10n/otp_failure_messages.dart';
import 'package:proxy_care_client/shared/widgets/failure_banner.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/mobile_number_input.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:proxy_care_client/shared/widgets/screen_heading.dart';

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
  late final TextEditingController _mobileDigitsController = TextEditingController(
    text: ref.read(mobileNumberControllerProvider).digits,
  );
  final TextEditingController _countryCodeController = TextEditingController(text: IndianMobileNumber.countryCode);

  @override
  void dispose() {
    _mobileDigitsController.dispose();
    _countryCodeController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final isCodeSent = await ref.read(mobileNumberControllerProvider.notifier).sendCode();
    if (!mounted || !isCodeSent) return;
    context.go(OnboardingRoutes.locationWithFrom(OnboardingRoutes.verifyOtp, widget.from));
  }

  void _back() => context.go(OnboardingRoutes.locationWithFrom(OnboardingRoutes.welcome, widget.from));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mobileNumberState = ref.watch(mobileNumberControllerProvider);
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
          ScreenHeading(heading: l10n.mobileNumberHeading, description: l10n.mobileNumberBody),
          const SizedBox(height: PcSpacing.space6),
          MobileNumberInput(
            countryCodeController: _countryCodeController,
            digitsController: _mobileDigitsController,
            error: mobileNumberState.isInvalid ? l10n.mobileNumberInvalid : null,
            onChanged: ref.read(mobileNumberControllerProvider.notifier).edit,
            onSubmitted: _sendCode,
          ),
          if (mobileNumberState.failure case final sendFailure?) ...[
            const SizedBox(height: PcSpacing.space4),
            FailureBanner(message: l10n.sendOtpFailureMessage(sendFailure)),
          ],
        ],
      ),
      actions: [
        Semantics(
          identifier: 'mobileNumber.sendOtp',
          child: PcButton(
            label: l10n.mobileNumberSendOtp,
            fullWidth: true,
            loading: mobileNumberState.isSending,
            onPressed: mobileNumberState.canSend ? _sendCode : null,
          ),
        ),
      ],
    );
  }
}
