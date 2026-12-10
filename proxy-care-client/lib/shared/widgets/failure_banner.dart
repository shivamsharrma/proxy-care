import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/theme/tokens/pc_colors.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';

/// The error banner for a failed save, send or upload; announced to
/// screen readers when it appears.
class FailureBanner extends StatelessWidget {
  const FailureBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return PcBanner.note(message: message, tone: PcTone.error, icon: const Icon(Icons.error_outline), live: true);
  }
}
