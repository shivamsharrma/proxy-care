import 'package:material_ui/material_ui.dart';

import '../../core/theme/pc_theme.dart';
import '../../core/theme/tokens/pc_shape.dart';
import '../../core/theme/tokens/pc_spacing.dart';

/// A placeholder block in `color-surface-container` standing in for
/// content that is loading (a list row, a card). Static: the design system
/// defines no motion (design-system-mapping.md, A34).
///
/// Skeletons are hidden from screen readers; label the loading region
/// once, for example with a `Semantics(label: …)` around the group.
class PcSkeleton extends StatelessWidget {
  /// A block of [height] and an optional [width] (fills the width when
  /// null), with corner [radius].
  const PcSkeleton({
    super.key,
    required this.height,
    this.width,
    this.radius = PcRadii.sm,
  }) : widthFactor = 1;

  /// A line of text in a style [height] tall; [widthFactor] of the
  /// available width.
  const PcSkeleton.line({
    super.key,
    this.height = PcSpacing.space4,
    this.widthFactor = 1,
  }) : width = null,
       radius = PcRadii.xs;

  /// Block height.
  final double height;

  /// Block width; null fills the available width.
  final double? width;

  /// Corner radius.
  final double radius;

  /// The share of the available width a [PcSkeleton.line] takes.
  final double widthFactor;

  @override
  Widget build(BuildContext context) {
    final block = ExcludeSemantics(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: context.pc.colors.surfaceContainer,
          borderRadius: BorderRadius.all(Radius.circular(radius)),
        ),
      ),
    );
    if (widthFactor >= 1) return block;
    return FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: widthFactor,
      child: block,
    );
  }
}
