import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/onboarding/domain/entities/onboarding_destination.dart';
import 'package:proxy_care_client/features/onboarding/providers/onboarding_providers.dart';
import 'package:proxy_care_client/features/onboarding/routes/onboarding_routes.dart';
import 'package:proxy_care_client/features/onboarding/presentation/controllers/session_start_controller.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/session_start_progress.dart';

/// Shown after sign-in and on launch with a session while the app
/// registers this app's role and finds where the person left off; then
/// it moves on (replacing itself). On failure it explains and offers
/// Retry.
class SessionStartScreen extends ConsumerWidget {
  const SessionStartScreen({super.key, this.from});

  /// The interrupted location (for example after an expired session).
  final String? from;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(sessionStartControllerProvider, (_, next) {
      if (next case AsyncData(:final value)) context.go(_target(ref, value));
    });
    final l10n = AppLocalizations.of(context);
    final sessionStartState = ref.watch(sessionStartControllerProvider);
    final sessionStartError = sessionStartState.isLoading ? null : sessionStartState.error;
    return OnboardingScaffold(
      body: sessionStartError == null ? const SessionStartLoading() : SessionStartFailed(error: sessionStartError),
      actions: [
        if (sessionStartError != null)
          PcButton(
            label: l10n.sessionStartRetry,
            fullWidth: true,
            onPressed: () => ref.invalidate(sessionStartControllerProvider),
          ),
      ],
    );
  }

  /// [from] when there is one outside the sign-in flow (the onboarding
  /// guard still stops it if it is ahead of [destination]), otherwise
  /// [destination]'s screen.
  String _target(WidgetRef ref, OnboardingDestination onboardingDestination) {
    final from = this.from;
    if (from != null && !OnboardingRoutes.isOnboardingPath(Uri.parse(from).path)) return from;
    return ref.read(onboardingJourneyProvider).locationOf(onboardingDestination);
  }
}
