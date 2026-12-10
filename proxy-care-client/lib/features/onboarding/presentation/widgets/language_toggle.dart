import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/di/locale_providers.dart';
import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/shared/models/app_language.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';

/// English / Hindi chips; choosing one switches the app's language.
class LanguageToggle extends ConsumerWidget {
  const LanguageToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selectedLanguage = ref.watch(appLanguageProvider).value ?? AppLanguage.english;
    Widget languageChip(AppLanguage language, String label) => PcChoiceChip(
      label: label,
      type: PcChipType.language,
      selected: selectedLanguage == language,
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
          languageChip(AppLanguage.english, l10n.languageEnglish),
          languageChip(AppLanguage.hindi, l10n.languageHindi),
        ],
      ),
    );
  }
}
