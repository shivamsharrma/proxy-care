import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/di/config_providers.dart';
import 'package:proxy_care_client/core/di/platform_providers.dart';
import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';

/// The Terms and Privacy links, opened in the browser.
class LegalLinks extends ConsumerWidget {
  const LegalLinks({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final env = ref.watch(envProvider);
    Widget legalLinkButton(String label, Uri? legalUrl) => PcButton(
      label: label,
      variant: PcButtonVariant.text,
      size: PcButtonSize.sm,
      onPressed: () async {
        if (legalUrl != null) await ref.read(externalLinkLauncherProvider).open(legalUrl);
      },
    );
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: PcSpacing.space2,
      children: [
        legalLinkButton(l10n.welcomeTermsLink, env.termsUrl),
        legalLinkButton(l10n.welcomePrivacyLink, env.privacyUrl),
      ],
    );
  }
}
