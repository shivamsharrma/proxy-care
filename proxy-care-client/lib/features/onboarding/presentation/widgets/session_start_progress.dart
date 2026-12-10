import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/error/failure/failure.dart';
import 'package:proxy_care_client/core/l10n/error_messages.dart';
import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/pc_theme.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_colors.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_typography.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';

/// A spinner and "setting things up" while the session starts.
class SessionStartLoading extends StatelessWidget {
  const SessionStartLoading({super.key});

  @override
  Widget build(BuildContext context) {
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
              style: PcTypeScale.bodyLg.copyWith(color: context.pc.colors.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

/// Why the session could not start; [error] is whatever the start threw.
class SessionStartFailed extends StatelessWidget {
  const SessionStartFailed({super.key, required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final error = this.error;
    return PcBanner.status(
      title: l10n.sessionStartErrorTitle,
      body: (error is AppFailure ? l10n.failureMessage(error) : null) ?? l10n.errorUnknown,
      tone: PcTone.error,
      icon: const Icon(Icons.error_outline),
      live: true,
    );
  }
}
