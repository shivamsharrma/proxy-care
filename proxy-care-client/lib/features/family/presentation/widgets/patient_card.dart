import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/pc_theme.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_colors.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_shape.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_sizes.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_typography.dart';
import 'package:proxy_care_client/shared/models/person_name.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/family/domain/entities/patient.dart';
import 'package:proxy_care_client/features/family/presentation/widgets/family_labels.dart';

/// A linked family member on Family linked (06): initials, name, relation,
/// age and sex, the mobility badge and an edit button. A long name wraps to
/// two lines and then ends with an ellipsis, never pushing the button off.
class PatientCard extends StatelessWidget {
  /// Creates the card for [patient].
  const PatientCard({super.key, required this.patient, required this.onEdit});

  /// The family member shown.
  final Patient patient;

  /// Opens the member in the Add family member form.
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.pc.colors;
    return PcCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PcAvatar(initials: PersonName.initialsOf(patient.fullName), size: PcAvatarSize.lg),
          const SizedBox(width: PcSpacing.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  patient.fullName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: PcTypeScale.listTitle.copyWith(color: colors.text),
                ),
                const SizedBox(height: PcSpacing.space1),
                Text(
                  l10n.familyPatientDetails(l10n.relationLabel(patient.relation), patient.age, l10n.sexLabel(patient.sex)),
                  style: PcTypeScale.listMeta.copyWith(color: colors.textMuted),
                ),
                const SizedBox(height: PcSpacing.space2),
                PcTag(label: l10n.mobilityLabel(patient.mobilityCategory), tone: PcTone.info),
              ],
            ),
          ),
          Semantics(
            identifier: 'familyLinked.edit.${patient.id}',
            child: PcIconButton(
              icon: const Icon(Icons.edit_outlined),
              semanticLabel: l10n.a11yFamilyEditMember(patient.fullName),
              onPressed: onEdit,
            ),
          ),
        ],
      ),
    );
  }
}

/// A [PatientCard]-shaped placeholder while the family list loads.
class PatientCardSkeleton extends StatelessWidget {
  /// Creates the placeholder.
  const PatientCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const PcCard(
      child: Row(
        children: [
          PcSkeleton(height: PcSizes.avatarLg, width: PcSizes.avatarLg, radius: PcRadii.full),
          SizedBox(width: PcSpacing.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PcSkeleton.line(widthFactor: 0.6),
                SizedBox(height: PcSpacing.space2),
                PcSkeleton.line(widthFactor: 0.4),
                SizedBox(height: PcSpacing.space2),
                PcSkeleton.line(widthFactor: 0.3),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
