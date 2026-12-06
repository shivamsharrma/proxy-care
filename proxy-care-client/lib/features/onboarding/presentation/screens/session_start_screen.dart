import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/core/l10n/error_messages.dart';
import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/pc_theme.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_colors.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_typography.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/onboarding/domain/entities/onboarding_destination.dart';
import 'package:proxy_care_client/features/onboarding/onboarding_providers.dart';
import 'package:proxy_care_client/features/onboarding/onboarding_routes.dart';
import 'package:proxy_care_client/features/onboarding/presentation/controllers/session_start_controller.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_scaffold.dart';

/// Shown after sign-in and on launch with a session while the app
/// registers this app's role and finds where the person left off; then
/// it moves on (replacing itself). On failure it explains and offers
/// Retry.
class SessionStartScreen extends ConsumerWidget {
  /// Creates the screen; [from] is where to resume when it is allowed.
  const SessionStartScreen({super.key, this.from});

  /// The interrupted location (for example after an expired session).
  final String? from;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(sessionStartControllerProvider, (_, next) {
      if (next case AsyncData(:final value)) context.go(_target(ref, value));
    });
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(sessionStartControllerProvider);
    final error = state.isLoading ? null : state.error;
    return OnboardingScaffold(
      body: error == null ? const _Loading() : _LoadFailed(failure: error),
      actions: [
        if (error != null)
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
  String _target(WidgetRef ref, OnboardingDestination destination) {
    final from = this.from;
    if (from != null && !OnboardingRoutes.isOnboardingPath(Uri.parse(from).path)) return from;
    return ref.read(onboardingJourneyProvider).locationOf(destination);
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    final colors = context.pc.colors;
    return Padding(
      padding: const EdgeInsets.only(top: PcSpacing.space12),
      child: Column(
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: PcSpacing.space6),
          Semantics(
            liveRegion: true,
            child: Text(
              AppLocalizations.of(context).sessionStartLoading,
              textAlign: TextAlign.center,
              style: PcTypeScale.bodyLg.copyWith(color: colors.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadFailed extends StatelessWidget {
  const _LoadFailed({required this.failure});

  final Object failure;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = this.failure;
    final message = failure is AppFailure ? l10n.failureMessage(failure) : null;
    return PcBanner.status(
      title: l10n.sessionStartErrorTitle,
      body: message ?? l10n.errorUnknown,
      tone: PcTone.error,
      icon: const Icon(Icons.error_outline),
      live: true,
    );
  }
}
