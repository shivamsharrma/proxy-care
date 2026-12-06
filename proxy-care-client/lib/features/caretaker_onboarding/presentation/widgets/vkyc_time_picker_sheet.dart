import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/di/platform_providers.dart';
import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/pc_theme.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_typography.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/vkyc_booking_window.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/widgets/caretaker_labels.dart';

/// Shows the video KYC time picker (C4 and Reschedule on C6) and returns
/// the confirmed call time, or null when it was closed without choosing.
/// [initial] pre-selects a time that is still offered.
Future<DateTime?> showVkycTimePicker(BuildContext context, {DateTime? initial}) => showModalBottomSheet<DateTime>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => VkycTimePickerSheet(initial: initial),
);

/// The picker's content: a date strip (today and the next 7 days that
/// still have a time) and the day's times as chips, 9:00 AM to 6:00 PM
/// India time every 30 minutes, at least an hour from now; then Confirm
/// time. Built from `PcDateCell` and time-slot `PcChoiceChip`s.
class VkycTimePickerSheet extends ConsumerStatefulWidget {
  /// Creates the content.
  const VkycTimePickerSheet({super.key, this.initial});

  /// The time to pre-select, when still offered.
  final DateTime? initial;

  @override
  ConsumerState<VkycTimePickerSheet> createState() => _VkycTimePickerSheetState();
}

class _VkycTimePickerSheetState extends ConsumerState<VkycTimePickerSheet> {
  static const _window = VkycBookingWindow();
  late final DateTime _now = ref.read(clockProvider)();
  late final List<DateTime> _days = _window.daysFrom(_now);
  late DateTime? _day = _initialDay();
  late DateTime? _time = _initialTime();

  DateTime? _initialDay() {
    final initial = widget.initial;
    if (initial != null && _days.contains(_window.dayOf(initial))) return _window.dayOf(initial);
    return _days.isEmpty ? null : _days.first;
  }

  DateTime? _initialTime() {
    final initial = widget.initial;
    final day = _day;
    if (initial == null || day == null) return null;
    return _window.timesOn(day, _now).contains(initial) ? initial : null;
  }

  void _chooseDay(DateTime day) => setState(() {
    _day = day;
    _time = null;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.pc.colors;
    final formatters = ref.watch(displayFormattersProvider);
    final day = _day;
    final time = _time;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(PcSpacing.space6, PcSpacing.space6, PcSpacing.space6, PcSpacing.space6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(l10n.caretakerPickerTitle, style: PcTypeScale.sheetTitle.copyWith(color: colors.text)),
            ),
            const SizedBox(height: PcSpacing.space2),
            Text(l10n.caretakerPickerZoneNote, style: PcTypeScale.bodyMd.copyWith(color: colors.textMuted)),
            const SizedBox(height: PcSpacing.space4),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final option in _days) ...[
                    if (option != _days.first) const SizedBox(width: PcSpacing.space2),
                    Semantics(
                      identifier: 'vkycPicker.day.${option.day}',
                      child: PcDateCell(
                        weekday: formatters.weekdayOf(option),
                        day: '${option.day}',
                        selected: option == day,
                        semanticLabel: l10n.callDayLabel(option, now: _now, formatters: formatters),
                        onTap: () => _chooseDay(option),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: PcSpacing.space4),
            Flexible(
              child: SingleChildScrollView(
                child: Wrap(
                  spacing: PcSpacing.space2,
                  runSpacing: PcSpacing.space2,
                  children: [
                    if (day != null)
                      for (final option in _window.timesOn(day, _now))
                        Semantics(
                          identifier: 'vkycPicker.time.${formatters.clockTimeInZone(option)}',
                          child: PcChoiceChip(
                            label: formatters.clockTimeInZone(option),
                            type: PcChipType.timeSlot,
                            selected: option == time,
                            onTap: () => setState(() => _time = option),
                          ),
                        ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: PcSpacing.space6),
            Semantics(
              identifier: 'vkycPicker.confirm',
              child: PcButton(
                label: l10n.caretakerPickerConfirm,
                fullWidth: true,
                onPressed: time == null ? null : () => Navigator.of(context).pop(time),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
