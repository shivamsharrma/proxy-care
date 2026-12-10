import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/pc_theme.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_typography.dart';

/// The photo upload in progress. The storage SDK reports no progress, so
/// the bar is indeterminate (OQ-9).
class PhotoUploadProgress extends StatelessWidget {
  const PhotoUploadProgress({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      liveRegion: true,
      label: l10n.caretakerPhotoUploading,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: PcSpacing.space2,
          children: [
            const LinearProgressIndicator(),
            Text(l10n.caretakerPhotoUploading, style: PcTypeScale.bodyMd.copyWith(color: context.pc.colors.textMuted)),
          ],
        ),
      ),
    );
  }
}
