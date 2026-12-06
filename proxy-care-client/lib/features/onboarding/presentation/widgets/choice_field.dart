import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/theme/pc_theme.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';

/// A labelled group of single-choice options (chips or selection cards)
/// with an inline [error] under it, styled like a text field's error.
class ChoiceField extends StatelessWidget {
  /// Creates the group.
  const ChoiceField({super.key, required this.label, required this.child, this.error});

  /// What to choose; ends with " *" when required.
  final String label;

  /// The options.
  final Widget child;

  /// The error message, or null.
  final String? error;

  @override
  Widget build(BuildContext context) {
    final pc = context.pc;
    final error = this.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PcSectionLabel(label),
        const SizedBox(height: PcSpacing.space2),
        child,
        if (error != null) ...[
          const SizedBox(height: PcSpacing.space1),
          Semantics(
            liveRegion: true,
            child: Text(error, style: pc.text.helper.copyWith(color: pc.colors.errorTone.accent)),
          ),
        ],
      ],
    );
  }
}

/// Choice chips that wrap, 8px apart.
class ChoiceChips<T extends Enum> extends StatelessWidget {
  /// Creates the chips for [options], labelled by [labelOf].
  const ChoiceChips({
    super.key,
    required this.options,
    required this.selected,
    required this.labelOf,
    required this.onTap,
    required this.idPrefix,
  });

  /// Every option, in order.
  final List<T> options;

  /// The chosen option, or null.
  final T? selected;

  /// An option's label.
  final String Function(T option) labelOf;

  /// Called with the tapped option.
  final ValueChanged<T> onTap;

  /// Prefix of each chip's stable semantics identifier (for Maestro).
  final String idPrefix;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: PcSpacing.space2,
      runSpacing: PcSpacing.space2,
      children: [
        for (final option in options)
          Semantics(
            identifier: '$idPrefix.${option.name}',
            child: PcChoiceChip(
              label: labelOf(option),
              selected: option == selected,
              onTap: () => onTap(option),
            ),
          ),
      ],
    );
  }
}
