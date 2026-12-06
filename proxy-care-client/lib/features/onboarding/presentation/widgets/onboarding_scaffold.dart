import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/connectivity/connectivity_monitor.dart';
import 'package:proxy_care_client/core/di/connectivity_providers.dart';
import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/pc_theme.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_colors.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';

/// The frame of every onboarding screen: an optional top app bar, an
/// offline banner while the device has no connection, scrolling content
/// and the bottom action area.
///
/// Back: with [onBack] the app bar shows a back arrow and the device back
/// button runs [onBack] (each screen names where back goes, so it does
/// not depend on how the screen was reached). Without it there is no back
/// arrow and the device back button leaves the app.
class OnboardingScaffold extends ConsumerWidget {
  /// Creates the frame.
  const OnboardingScaffold({
    super.key,
    required this.body,
    this.title,
    this.onBack,
    this.actions = const [],
    this.onRefresh,
  });

  /// The app bar title; null shows no app bar (Welcome).
  final String? title;

  /// Where back goes; null leaves the app.
  final VoidCallback? onBack;

  /// The screen content.
  final Widget body;

  /// Full-width buttons at the bottom, primary first.
  final List<Widget> actions;

  /// Pull-to-refresh; null turns it off.
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = this.title;
    final onBack = this.onBack;
    final scaffold = Scaffold(
      backgroundColor: context.pc.colors.bg,
      appBar: title == null
          ? null
          : PcTopAppBar(
              title: title,
              leading: onBack == null ? PcAppBarLeading.none : PcAppBarLeading.back,
              onLeadingPressed: onBack,
            ),
      body: SafeArea(
        top: title == null,
        bottom: actions.isEmpty,
        child: PcConstrainedContent(
          child: Column(
            children: [
              if (_isOffline(ref)) const _OfflineBanner(),
              Expanded(
                child: _refreshable(
                  SingleChildScrollView(
                    physics: onRefresh == null ? null : const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      PcSpacing.textInset,
                      PcSpacing.space6,
                      PcSpacing.textInset,
                      PcSpacing.space6,
                    ),
                    child: body,
                  ),
                ),
              ),
              if (actions.isNotEmpty) PcBottomActionArea(children: actions),
            ],
          ),
        ),
      ),
    );
    if (onBack == null) return scaffold;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onBack();
      },
      child: scaffold,
    );
  }

  Widget _refreshable(Widget scrollable) {
    final onRefresh = this.onRefresh;
    return onRefresh == null ? scrollable : RefreshIndicator(onRefresh: onRefresh, child: scrollable);
  }

  static bool _isOffline(WidgetRef ref) => ref.watch(connectivityStatusProvider).value == ConnectivityStatus.offline;
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        PcSpacing.cardInset,
        PcSpacing.space2,
        PcSpacing.cardInset,
        0,
      ),
      child: PcBanner.note(
        message: AppLocalizations.of(context).onboardingOfflineBanner,
        tone: PcTone.warning,
        icon: const Icon(Icons.cloud_off_outlined),
        live: true,
      ),
    );
  }
}
