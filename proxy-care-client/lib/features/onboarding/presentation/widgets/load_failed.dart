import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/theme/tokens/pc_colors.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';

/// A screen's "couldn't load" state: the [message] and a Retry button.
class LoadFailed extends StatelessWidget {
  /// Creates the state.
  const LoadFailed({super.key, required this.message, required this.retryLabel, required this.onRetry});

  /// What went wrong, in the spec's words.
  final String message;

  /// The Retry button's label.
  final String retryLabel;

  /// Loads again.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PcBanner.note(message: message, tone: PcTone.error, icon: const Icon(Icons.error_outline), live: true),
        const SizedBox(height: PcSpacing.space4),
        PcButton(label: retryLabel, variant: PcButtonVariant.outlined, fullWidth: true, onPressed: onRetry),
      ],
    );
  }
}
