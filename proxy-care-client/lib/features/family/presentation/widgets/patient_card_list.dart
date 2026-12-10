import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/features/family/domain/entities/patient.dart';
import 'package:proxy_care_client/features/family/routes/family_routes.dart';
import 'package:proxy_care_client/features/family/presentation/widgets/patient_card.dart';

/// One card per linked family member, each with Edit.
class PatientCardList extends StatelessWidget {
  const PatientCardList({super.key, required this.patients});

  final List<Patient> patients;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: PcSpacing.space3,
      children: [for (final patient in patients) PatientCard(patient: patient, onEdit: () => _edit(context, patient))],
    );
  }

  static void _edit(BuildContext context, Patient patient) {
    final patientId = patient.id;
    if (patientId != null) context.go(FamilyRoutes.editMemberLocation(patientId));
  }
}

/// Two card-shaped placeholders, announced once to screen readers.
class PatientCardListSkeleton extends StatelessWidget {
  const PatientCardListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context).a11yFamilyLoading,
      liveRegion: true,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: PcSpacing.space3,
        children: [PatientCardSkeleton(), PatientCardSkeleton()],
      ),
    );
  }
}
