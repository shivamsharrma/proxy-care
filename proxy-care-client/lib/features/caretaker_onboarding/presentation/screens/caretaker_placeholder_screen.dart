import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/pc_theme.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';

/// Stands in for the Caretaker app's Home (P1) until `service-booking`
/// builds it, so routing works end to end. A root of the app: back leaves
/// it.
class CaretakerPlaceholderScreen extends StatelessWidget {
  /// Creates the placeholder titled [title].
  const CaretakerPlaceholderScreen({super.key, required this.title});

  /// The screen's title.
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.pc.colors.bg,
      appBar: PcTopAppBar(title: title, leading: PcAppBarLeading.none),
      body: Padding(
        padding: const EdgeInsets.all(PcSpacing.textInset),
        child: PcEmptyState(message: AppLocalizations.of(context).onboardingPlaceholderBody),
      ),
    );
  }
}
