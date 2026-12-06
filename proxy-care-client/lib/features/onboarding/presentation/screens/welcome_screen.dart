import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/config/app_variant.dart';
import 'package:proxy_care_client/core/di/config_providers.dart';
import 'package:proxy_care_client/core/di/locale_providers.dart';
import 'package:proxy_care_client/core/di/platform_providers.dart';
import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/pc_theme.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_typography.dart';
import 'package:proxy_care_client/shared/models/app_language.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/onboarding/onboarding_routes.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_scaffold.dart';

/// 01 Welcome (both apps): this app's value propositions, the language
/// toggle, Get started and the legal links. The app decides the role, so
/// there is no role choice. Back leaves the app.
class WelcomeScreen extends ConsumerWidget {
  /// Creates the screen; [from] is where to resume after sign-in.
  const WelcomeScreen({super.key, this.from});

  /// The interrupted location, carried through sign-in.
  final String? from;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final variant = ref.watch(appVariantProvider);
    return OnboardingScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Align(alignment: AlignmentDirectional.centerEnd, child: _LanguageToggle()),
          const SizedBox(height: PcSpacing.space8),
          Semantics(
            header: true,
            child: Text(l10n.welcomeTitle, style: PcTypeScale.h1.copyWith(color: context.pc.colors.text)),
          ),
          const SizedBox(height: PcSpacing.space3),
          Text(
            _subtitle(l10n, variant),
            style: PcTypeScale.bodyLg.copyWith(color: context.pc.colors.textMuted),
          ),
          const SizedBox(height: PcSpacing.space8),
          for (final (icon, text) in _valuePropositions(l10n, variant)) _ValueProposition(icon: icon, text: text),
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
        const _LegalLinks(),
      ],
    );
  }

  static String _subtitle(AppLocalizations l10n, AppVariant variant) => switch (variant) {
    AppVariant.user => l10n.welcomeUserSubtitle,
    AppVariant.caretaker => l10n.welcomeCaretakerSubtitle,
  };

  static List<(IconData, String)> _valuePropositions(AppLocalizations l10n, AppVariant variant) => switch (variant) {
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

class _LanguageToggle extends ConsumerWidget {
  const _LanguageToggle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selected = ref.watch(appLanguageProvider).value ?? AppLanguage.english;
    Widget chip(AppLanguage language, String label) => PcChoiceChip(
      label: label,
      type: PcChipType.language,
      selected: selected == language,
      onTap: () async {
        await ref.read(appLanguageProvider.notifier).select(language);
      },
    );
    return Semantics(
      container: true,
      label: l10n.a11yLanguageToggle,
      child: Wrap(
        spacing: PcSpacing.space2,
        children: [
          chip(AppLanguage.english, l10n.languageEnglish),
          chip(AppLanguage.hindi, l10n.languageHindi),
        ],
      ),
    );
  }
}

class _ValueProposition extends StatelessWidget {
  const _ValueProposition({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: PcSpacing.space4),
      child: Row(
        children: [
          PcIconWell(icon: Icon(icon)),
          const SizedBox(width: PcSpacing.space3),
          Expanded(
            child: Text(text, style: PcTypeScale.bodyLg.copyWith(color: context.pc.colors.text)),
          ),
        ],
      ),
    );
  }
}

class _LegalLinks extends ConsumerWidget {
  const _LegalLinks();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final env = ref.watch(envProvider);
    Widget link(String label, Uri? url) => PcButton(
      label: label,
      variant: PcButtonVariant.text,
      size: PcButtonSize.sm,
      onPressed: () async {
        if (url != null) await ref.read(externalLinkLauncherProvider).open(url);
      },
    );
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: PcSpacing.space2,
      children: [
        link(l10n.welcomeTermsLink, env.termsUrl),
        link(l10n.welcomePrivacyLink, env.privacyUrl),
      ],
    );
  }
}
