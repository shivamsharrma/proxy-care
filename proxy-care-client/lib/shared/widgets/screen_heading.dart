import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/theme/pc_theme.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_typography.dart';

/// A screen's heading with an optional muted [description] under it.
class ScreenHeading extends StatelessWidget {
  const ScreenHeading({super.key, required this.heading, this.description});

  final String heading;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final pcColors = context.pc.colors;
    final description = this.description;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(heading, style: PcTypeScale.h2.copyWith(color: pcColors.text)),
        if (description != null) ...[
          const SizedBox(height: PcSpacing.space2),
          Text(description, style: PcTypeScale.bodyLg.copyWith(color: pcColors.textMuted)),
        ],
      ],
    );
  }
}
