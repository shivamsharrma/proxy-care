import 'package:material_ui/material_ui.dart';

import '../../core/theme/pc_theme.dart';
import '../../core/theme/tokens/pc_shape.dart';
import '../../core/theme/tokens/pc_sizes.dart';
import 'pc_empty_state.dart';

/// The caretaker's 96×120 portrait photo frame: a dashed `radius-lg`
/// placeholder with a person icon until a photo exists, then the photo
/// cropped to fill, inside a 1px `color-border`.
class PcPortraitPhotoFrame extends StatelessWidget {
  /// Creates a frame showing [photo], or the placeholder when it is null.
  const PcPortraitPhotoFrame({
    super.key,
    required this.semanticLabel,
    this.photo,
  });

  /// The photo, or null for the placeholder.
  final ImageProvider? photo;

  /// What the frame shows ("Your photo" / "No photo yet").
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.pc.colors;
    final photo = this.photo;
    final Widget content = photo == null
        ? CustomPaint(
            painter: PcDashedBorderPainter(color: colors.outlineVariant, radius: PcRadii.lg),
            child: Center(
              child: Icon(Icons.person_outline, size: PcSizes.iconEmptyState, color: colors.outline),
            ),
          )
        : DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: Border.all(color: colors.border, width: PcBorders.thin),
              borderRadius: const BorderRadius.all(Radius.circular(PcRadii.lg)),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(PcRadii.lg)),
              child: Image(image: photo, fit: BoxFit.cover),
            ),
          );
    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: SizedBox(
          width: PcSizes.portraitFrameWidth,
          height: PcSizes.portraitFrameHeight,
          child: content,
        ),
      ),
    );
  }
}
