import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/di/platform_providers.dart';
import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/pc_theme.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/controllers/photo_identity_controller.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/l10n/caretaker_call_time_labels.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/widgets/vkyc_time_picker_sheet.dart';
import 'package:proxy_care_client/shared/widgets/screen_heading.dart';

/// The video KYC call time, the picker and its inline error.
class CallTimeSection extends ConsumerWidget {
  const CallTimeSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pcTheme = context.pc;
    final photoIdentityState = ref.watch(photoIdentityProvider);
    final chosenCallAt = photoIdentityState.callAt;
    final callTimeText = chosenCallAt == null ? l10n.caretakerCallChoose : l10n.callTimeLabel(chosenCallAt, now: ref.read(clockProvider)(), formatters: ref.watch(displayFormattersProvider));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeading(heading: l10n.caretakerCallHeading, description: l10n.caretakerCallBody),
        const SizedBox(height: PcSpacing.space4),
        Semantics(
          identifier: 'photoIdentity.callTime',
          child: PcListGroup(
            children: [
              PcListRow(
                title: callTimeText,
                meta: l10n.caretakerCallTimeLabel,
                leading: const PcIconWell(icon: Icon(Icons.event_outlined)),
                onTap: photoIdentityState.isBooking ? null : () => _chooseCallTime(context, ref, chosenCallAt),
              ),
            ],
          ),
        ),
        if (photoIdentityState.isCallTimeInPast) ...[
          const SizedBox(height: PcSpacing.space1),
          Semantics(
            liveRegion: true,
            child: Text(l10n.caretakerCallTimeInPast, style: pcTheme.text.helper.copyWith(color: pcTheme.colors.errorTone.accent)),
          ),
        ],
      ],
    );
  }

  Future<void> _chooseCallTime(BuildContext context, WidgetRef ref, DateTime? currentCallAt) async {
    final chosenCallTime = await showVkycTimePicker(context, initial: currentCallAt);
    if (chosenCallTime != null) ref.read(photoIdentityProvider.notifier).chooseCallTime(chosenCallTime);
  }
}
