import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/pc_theme.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';

/// Stands in for the User app's Home (B1) until `service-booking` builds
/// it, so routing works end to end.
///
/// Back goes to [backLocation] when set; otherwise it leaves the app.
class FamilyPlaceholderScreen extends StatelessWidget {
  /// Creates the placeholder titled [title].
  const FamilyPlaceholderScreen({super.key, required this.title, this.backLocation});

  /// The screen's title.
  final String title;

  /// Where back goes; null leaves the app.
  final String? backLocation;

  @override
  Widget build(BuildContext context) {
    final backLocation = this.backLocation;
    final scaffold = Scaffold(
      backgroundColor: context.pc.colors.bg,
      appBar: PcTopAppBar(
        title: title,
        leading: backLocation == null ? PcAppBarLeading.none : PcAppBarLeading.back,
        onLeadingPressed: backLocation == null ? null : () => context.go(backLocation),
      ),
      body: Padding(
        padding: const EdgeInsets.all(PcSpacing.textInset),
        child: PcEmptyState(message: AppLocalizations.of(context).onboardingPlaceholderBody),
      ),
    );
    if (backLocation == null) return scaffold;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(backLocation);
      },
      child: scaffold,
    );
  }
}
