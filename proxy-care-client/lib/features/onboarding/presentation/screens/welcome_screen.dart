import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/config/app_variant.dart';
import 'package:proxy_care_client/core/di/config_providers.dart';
import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/pc_theme.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_typography.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/onboarding/routes/onboarding_routes.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/language_toggle.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/legal_links.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/value_proposition.dart';

/// 01 Welcome (both apps): this app's value propositions, the language
/// toggle, Get started and the legal links. The app decides the role, so
/// there is no role choice. Back leaves the app.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key, this.from});

  /// The interrupted location, carried through sign-in.
  final String? from;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final appVariant = ref.watch(appVariantProvider);
    return OnboardingScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Align(alignment: AlignmentDirectional.centerEnd, child: LanguageToggle()),
          const SizedBox(height: PcSpacing.space8),
          Semantics(
            header: true,
            child: Text(l10n.welcomeTitle, style: PcTypeScale.h1.copyWith(color: context.pc.colors.text)),
          ),
          const SizedBox(height: PcSpacing.space3),
          Text(
            _subtitle(l10n, appVariant),
            style: PcTypeScale.bodyLg.copyWith(color: context.pc.colors.textMuted),
          ),
          const SizedBox(height: PcSpacing.space8),
          for (final (icon, text) in _valuePropositions(l10n, appVariant)) ValueProposition(icon: icon, text: text),
        ],
      ),
      actions: [
        Semantics(
          identifier: 'welcome.getStarted',
          child: PcButton(
            label: l10n.welcomeGetStarted,
            fullWidth: true,
            onPressed: () => context.go(OnboardingRoutes.locationWithFrom(OnboardingRoutes.mobileNumber, from)),
          ),
        ),
        const LegalLinks(),
      ],
    );
  }

  static String _subtitle(AppLocalizations l10n, AppVariant appVariant) => switch (appVariant) {
    AppVariant.user => l10n.welcomeUserSubtitle,
    AppVariant.caretaker => l10n.welcomeCaretakerSubtitle,
  };

  static List<(IconData, String)> _valuePropositions(AppLocalizations l10n, AppVariant appVariant) => switch (appVariant) {
    AppVariant.user => [
      (Icons.local_hospital_outlined, l10n.welcomeUserValueCompanion),
      (Icons.location_on_outlined, l10n.welcomeUserValueUpdates),
      (Icons.verified_user_outlined, l10n.welcomeUserValuePayments),
    ],
    AppVariant.caretaker => [
      (Icons.currency_rupee, l10n.welcomeCaretakerValueEarn),
      (Icons.schedule, l10n.welcomeCaretakerValueFlexible),
      (Icons.account_balance_outlined, l10n.welcomeCaretakerValuePayouts),
    ],
  };
}
