import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/theme/pc_theme.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_typography.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';

/// One reason to use the app: an icon and a line of text.
class ValueProposition extends StatelessWidget {
  const ValueProposition({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: PcSpacing.space4),
      child: Row(
        children: [
          PcIconWell(icon: Icon(icon)),
          const SizedBox(width: PcSpacing.space3),
          Expanded(
            child: Text(text, style: PcTypeScale.bodyLg.copyWith(color: context.pc.colors.text)),
          ),
        ],
      ),
    );
  }
}
