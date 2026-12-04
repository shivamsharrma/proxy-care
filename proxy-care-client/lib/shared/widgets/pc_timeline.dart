import 'package:material_ui/material_ui.dart';

import '../../core/theme/pc_theme.dart';
import '../../core/theme/tokens/pc_colors.dart';
import '../../core/theme/tokens/pc_sizes.dart';
import '../../core/theme/tokens/pc_spacing.dart';
import '../../core/theme/tokens/pc_typography.dart';

/// Where a [PcTimelineEntry] stands.
enum PcTimelineState {
  /// Finished: a filled check in `color-primary-500`.
  done,

  /// Happening now or waiting on someone: a ring in the warning accent.
  current,

  /// Not started: an empty ring in `color-outline`.
  pending,

  /// Went wrong and needs action: an error icon in the error accent.
  failed,
}

/// One step of a [PcTimeline].
final class PcTimelineEntry {
  /// Creates an entry.
  const PcTimelineEntry({
    required this.title,
    required this.state,
    required this.stateLabel,
    this.body,
    this.action,
  });

  /// What the step is ("Video KYC call").
  final String title;

  /// Where it stands.
  final PcTimelineState state;

  /// The state in words ("Done"), read before the title so status never
  /// relies on the icon alone.
  final String stateLabel;

  /// Detail ("Tomorrow, 11:00 AM IST").
  final String? body;

  /// An inline action under the body, usually a text `PcButton`.
  final Widget? action;
}

/// A vertical status timeline: a 24px state icon per step joined by a 2px
/// connector, `list-title` titles and muted `list-meta` bodies. The
/// connector below a done step is `color-primary-500`, otherwise
/// `color-outline-variant`.
class PcTimeline extends StatelessWidget {
  /// Creates a timeline of [entries], top to bottom.
  const PcTimeline({super.key, required this.entries});

  /// The steps, in order.
  final List<PcTimelineEntry> entries;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < entries.length; i++) _TimelineRow(entry: entries[i], isLast: i == entries.length - 1),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.entry, required this.isLast});

  final PcTimelineEntry entry;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = context.pc.colors;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: PcSizes.stateIcon,
            child: Column(
              children: [
                _icon(colors),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: PcSizes.timelineConnector,
                      margin: const EdgeInsets.symmetric(vertical: PcSpacing.space1),
                      color: entry.state == PcTimelineState.done ? colors.primary : colors.outlineVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: PcSpacing.space3),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : PcSpacing.space5),
              child: _content(colors),
            ),
          ),
        ],
      ),
    );
  }

  Widget _icon(PcColors colors) {
    final (icon, color) = switch (entry.state) {
      PcTimelineState.done => (Icons.check_circle, colors.primary),
      PcTimelineState.current => (Icons.radio_button_checked, colors.warningTone.accent),
      PcTimelineState.pending => (Icons.radio_button_unchecked, colors.outline),
      PcTimelineState.failed => (Icons.error, colors.errorTone.accent),
    };
    return Icon(icon, size: PcSizes.stateIcon, color: color);
  }

  Widget _content(PcColors colors) {
    final body = entry.body;
    final action = entry.action;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(label: entry.stateLabel, child: const SizedBox.shrink()),
              Text(entry.title, style: PcTypeScale.listTitle.copyWith(color: colors.text)),
              if (body != null) Text(body, style: PcTypeScale.listMeta.copyWith(color: colors.textMuted)),
            ],
          ),
        ),
        if (action != null) ...[
          const SizedBox(height: PcSpacing.space2),
          action,
        ],
      ],
    );
  }
}
