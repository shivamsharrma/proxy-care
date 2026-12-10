import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/di/platform_providers.dart';
import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_colors.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/controllers/photo_identity_controller.dart';
import 'package:proxy_care_client/shared/widgets/screen_heading.dart';

/// The portrait frame, the guidance and the camera actions.
class PhotoSection extends ConsumerWidget {
  const PhotoSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final photoIdentityState = ref.watch(photoIdentityProvider);
    final photoIdentityController = ref.read(photoIdentityProvider.notifier);
    final takenPhoto = photoIdentityState.photo;
    final canOpenSettings = ref.watch(cameraPermissionProvider).canOpenSettings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeading(heading: l10n.caretakerPhotoHeading, description: l10n.caretakerPhotoGuidance),
        const SizedBox(height: PcSpacing.space4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: PcSpacing.space4,
          children: [
            PcPortraitPhotoFrame(
              photo: takenPhoto == null ? null : MemoryImage(takenPhoto.bytes),
              semanticLabel: takenPhoto == null ? l10n.a11yCaretakerPhotoEmpty : l10n.a11yCaretakerPhotoTaken,
            ),
            Expanded(
              child: Semantics(
                identifier: takenPhoto == null ? 'photoIdentity.takePhoto' : 'photoIdentity.replacePhoto',
                child: PcButton(
                  label: takenPhoto == null ? l10n.caretakerPhotoTake : l10n.caretakerPhotoReplace,
                  variant: PcButtonVariant.outlined,
                  fullWidth: true,
                  onPressed: photoIdentityState.isBooking ? null : photoIdentityController.takePhoto,
                ),
              ),
            ),
          ],
        ),
        if (photoIdentityState.cameraProblem case final cameraProblem?) ...[
          const SizedBox(height: PcSpacing.space4),
          CameraProblemNote(cameraProblem: cameraProblem, onOpenSettings: canOpenSettings ? photoIdentityController.openSettings : null),
        ],
      ],
    );
  }
}

/// Why the camera did not open; for a refused permission, Open settings
/// where the device has settings to open (not in a browser).
class CameraProblemNote extends StatelessWidget {
  const CameraProblemNote({super.key, required this.cameraProblem, required this.onOpenSettings});

  final CameraProblem cameraProblem;

  /// Null where there are no settings to open (a browser).
  final Future<void> Function()? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (cameraProblem == CameraProblem.unavailable) {
      return PcBanner.note(message: l10n.caretakerPhotoCameraUnavailable, tone: PcTone.warning, icon: const Icon(Icons.no_photography_outlined), live: true);
    }
    final permissionDeniedNote = PcBanner.note(message: l10n.caretakerPhotoPermissionDenied, tone: PcTone.warning, icon: const Icon(Icons.no_photography_outlined), live: true);
    final openSettings = onOpenSettings;
    if (openSettings == null) return permissionDeniedNote;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: PcSpacing.space2,
      children: [
        permissionDeniedNote,
        Semantics(
          identifier: 'photoIdentity.openSettings',
          child: PcButton(label: l10n.caretakerPhotoOpenSettings, variant: PcButtonVariant.text, onPressed: openSettings),
        ),
      ],
    );
  }
}
