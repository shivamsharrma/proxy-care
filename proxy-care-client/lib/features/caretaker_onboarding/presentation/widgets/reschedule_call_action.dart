import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/pc_theme.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/controllers/under_review_controller.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/widgets/vkyc_time_picker_sheet.dart';

/// "Reschedule call" with the past-time error above it. Closing the
/// picker without choosing keeps the booked time.
class RescheduleCallAction extends ConsumerWidget {
  const RescheduleCallAction({super.key, required this.underReviewState});

  final UnderReviewState underReviewState;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pcTheme = context.pc;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (underReviewState.isCallTimeInPast)
          Semantics(
            liveRegion: true,
            child: Text(l10n.caretakerCallTimeInPast, style: pcTheme.text.helper.copyWith(color: pcTheme.colors.errorTone.accent)),
          ),
        Semantics(
          identifier: 'underReview.reschedule',
          child: PcButton(
            label: l10n.caretakerReviewReschedule,
            variant: PcButtonVariant.text,
            loading: underReviewState.isRescheduling,
            onPressed: underReviewState.isRescheduling ? null : () => _reschedule(context, ref),
          ),
        ),
      ],
    );
  }

  Future<void> _reschedule(BuildContext context, WidgetRef ref) async {
    final chosenCallTime = await showVkycTimePicker(context, initial: underReviewState.progress.vkycCallAt);
    if (chosenCallTime == null || !context.mounted) return;
    final isRescheduled = await ref.read(underReviewProvider.notifier).reschedule(chosenCallTime);
    if (isRescheduled && context.mounted) showPcSnackBar(context, AppLocalizations.of(context).caretakerReviewRescheduled);
  }
}
