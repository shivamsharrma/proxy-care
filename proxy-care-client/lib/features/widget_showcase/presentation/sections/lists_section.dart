import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/tokens/pc_colors.dart';
import '../../../../shared/widgets/design_system.dart';
import '../widgets/showcase_layout.dart';

/// `PcListGroup`, `PcListRow`, `PcChecklistRow`, `PcIconWell`,
/// `PcSectionLabel` and `PcTimeline`.
class ListsSection extends StatelessWidget {
  /// Creates the section.
  const ListsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ShowcaseSection(
      title: 'Lists',
      description:
          'Grouped rows with dividers. A row with onTap shows a chevron; a '
          'row without it is static.',
      specimens: [
        ShowcaseSpecimen(
          label: 'PcListGroup · PcListRow',
          child: PcListGroup(
            children: [
              PcListRow(
                title: 'Linked row with amount and status',
                meta: 'Mon 17 · 10:00 AM',
                leading: const PcIconWell(icon: Icon(Icons.event_outlined)),
                trailingAmount: '₹1,200',
                trailingStatus: const PcStatusBadge(
                  label: 'Paid',
                  tone: PcTone.success,
                ),
                onTap: () => showShowcaseFeedback(context, 'First row tapped'),
              ),
              PcListRow(
                title: 'Pending row',
                meta: 'Tue 18 · 2:30 PM',
                leading: const PcIconWell(
                  icon: Icon(Icons.schedule),
                  tone: PcTone.warning,
                ),
                trailingAmount: '₹300',
                trailingStatus: const PcStatusBadge(
                  label: 'Pending',
                  tone: PcTone.warning,
                ),
                onTap: () => showShowcaseFeedback(context, 'Second row tapped'),
              ),
              const PcListRow(
                title: 'Static row',
                meta: 'No onTap, so no chevron',
              ),
              const PcListRow(title: 'Title only'),
            ],
          ),
        ),
        ShowcaseSpecimen(
          label: 'PcListGroup · PcChecklistRow',
          note: 'Done and current steps open; a step to do is locked.',
          child: PcListGroup(
            children: [
              PcChecklistRow(
                title: 'Mobile number',
                state: PcChecklistState.done,
                statusLabel: 'Done',
                onTap: () => showShowcaseFeedback(context, 'Done step tapped'),
              ),
              PcChecklistRow(
                title: 'Basic information',
                meta: 'Step 2 of 4',
                state: PcChecklistState.current,
                statusLabel: 'Current',
                onTap: () => showShowcaseFeedback(context, 'Current step tapped'),
              ),
              const PcChecklistRow(
                title: 'Payout account',
                state: PcChecklistState.todo,
                statusLabel: 'To do',
              ),
            ],
          ),
        ),
        ShowcaseSpecimen(
          label: 'PcTimeline',
          child: PcTimeline(
            entries: [
              const PcTimelineEntry(
                title: 'Application submitted',
                body: 'Today, 10:30 AM',
                state: PcTimelineState.done,
                stateLabel: 'Done',
              ),
              PcTimelineEntry(
                title: 'Video KYC call',
                body: 'Tomorrow, 11:00 AM IST',
                state: PcTimelineState.current,
                stateLabel: 'Current',
                action: PcButton(
                  label: 'Reschedule call',
                  variant: PcButtonVariant.text,
                  size: PcButtonSize.sm,
                  onPressed: () => showShowcaseFeedback(context, 'Reschedule'),
                ),
              ),
              const PcTimelineEntry(
                title: 'Bank account check',
                body: "We couldn't deposit ₹1 to this account.",
                state: PcTimelineState.failed,
                stateLabel: 'Failed',
              ),
              const PcTimelineEntry(
                title: 'Application approved',
                state: PcTimelineState.pending,
                stateLabel: 'Not started',
              ),
            ],
          ),
        ),
        ShowcaseSpecimen(
          label: 'PcIconWell · tones',
          child: ShowcaseWrap(
            children: [
              for (final tone in PcTone.values) PcIconWell(icon: const Icon(Icons.check), tone: tone),
            ],
          ),
        ),
        const ShowcaseSpecimen(
          label: 'PcSectionLabel',
          child: ShowcaseColumn(
            children: [
              PcSectionLabel('Upcoming'),
              PcSectionLabel(
                'With a trailing badge',
                trailing: PcCountBadge(count: 3),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
