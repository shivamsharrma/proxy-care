import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/pc_theme.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_colors.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_typography.dart';
import 'package:proxy_care_client/shared/models/indian_mobile_number.dart';
import 'package:proxy_care_client/shared/models/sex.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:proxy_care_client/features/family/family_routes.dart';
import 'package:proxy_care_client/features/family/presentation/controllers/family_member_form_controller.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/choice_field.dart';
import 'package:proxy_care_client/features/family/presentation/l10n/family_value_labels.dart';
import 'package:proxy_care_client/features/family/presentation/l10n/family_field_error_messages.dart';
import 'package:proxy_care_client/features/family/presentation/l10n/family_failure_messages.dart';
import 'package:proxy_care_client/features/family/presentation/widgets/family_member_fields.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/load_failed.dart';
import 'package:proxy_care_client/features/family/domain/enums/relation.dart';

/// 05 Add family member (User app): a new member, or the linked member
/// [patientId] pre-filled for editing. Save family member saves and opens
/// Family linked.
///
/// Back: while editing, or adding another member, to Family linked
/// (discarding the changes); while adding the first member, to User
/// profile.
class FamilyMemberFormScreen extends ConsumerWidget {
  const FamilyMemberFormScreen({super.key, this.patientId});

  /// The member to edit; null adds a new one.
  final String? patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = familyMemberFormProvider(patientId);
    OnboardingScaffold scaffoldOf(Widget body) => OnboardingScaffold(
      title: patientId == null ? l10n.familyMemberAddTitle : l10n.familyMemberEditTitle,
      onBack: () => context.go(patientId == null ? FamilyRoutes.profile.location() : FamilyRoutes.familyLinked.location()),
      body: body,
    );
    return ref
        .watch(provider)
        .when(
          data: (_) => _FamilyMemberForm(patientId: patientId),
          loading: () => scaffoldOf(const Center(child: CircularProgressIndicator())),
          error: (_, _) => scaffoldOf(
            LoadFailed(
              message: l10n.familyMemberLoadError,
              retryLabel: l10n.familyMemberRetry,
              onRetry: () => ref.invalidate(provider),
            ),
          ),
        );
  }
}

class _FamilyMemberForm extends ConsumerStatefulWidget {
  const _FamilyMemberForm({required this.patientId});

  final String? patientId;

  @override
  ConsumerState<_FamilyMemberForm> createState() => _FamilyMemberFormState();
}

class _FamilyMemberFormState extends ConsumerState<_FamilyMemberForm> {
  late final FamilyMemberFormState _initialFormState = ref.read(familyMemberFormProvider(widget.patientId)).requireValue;
  late final TextEditingController _fullNameController = TextEditingController(text: _initialFormState.draft.fullName);
  late final TextEditingController _ageController = TextEditingController(text: _initialFormState.draft.age);
  late final TextEditingController _countryCodeController = TextEditingController(text: IndianMobileNumber.countryCode);
  late final TextEditingController _mobileController = TextEditingController(text: _initialFormState.draft.mobile);
  late final TextEditingController _addressController = TextEditingController(text: _initialFormState.draft.address);
  late final TextEditingController _healthNotesController = TextEditingController(text: _initialFormState.draft.healthNotes);

  @override
  void dispose() {
    for (final textEditingController in [
      _fullNameController,
      _ageController,
      _countryCodeController,
      _mobileController,
      _addressController,
      _healthNotesController,
    ]) {
      textEditingController.dispose();
    }
    super.dispose();
  }

  Future<void> _saveFamilyMember() async {
    final isSaved = await ref.read(familyMemberFormProvider(widget.patientId).notifier).save();
    if (!mounted || !isSaved) return;
    context.go(FamilyRoutes.familyLinked.location());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = familyMemberFormProvider(widget.patientId);
    final form = ref.watch(provider).requireValue;
    final familyMemberFormController = ref.read(provider.notifier);
    final saveFailure = form.saveFailure;
    final failureMessage = saveFailure == null ? null : l10n.saveFailureMessage(saveFailure);
    final relationError = form.relationError;
    final sexError = form.sexError;
    final mobilityError = form.mobilityError;
    final backsToFamilyLinked = form.isEditing || form.hasFamilyMember;
    return OnboardingScaffold(
      title: form.isEditing ? l10n.familyMemberEditTitle : l10n.familyMemberAddTitle,
      onBack: () => context.go(backsToFamilyLinked ? FamilyRoutes.familyLinked.location() : FamilyRoutes.profile.location()),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.familyMemberHeading, style: PcTypeScale.h2.copyWith(color: context.pc.colors.text)),
          const SizedBox(height: PcSpacing.space6),
          ChoiceField(
            label: l10n.familyMemberRelationLabel,
            error: relationError == null ? null : l10n.familyMemberFieldErrorMessage(relationError),
            child: ChoiceChips<Relation>(
              options: Relation.values,
              selected: form.draft.relation,
              labelOf: l10n.relationLabel,
              onTap: familyMemberFormController.toggleRelation,
              idPrefix: 'familyMember.relation',
            ),
          ),
          const SizedBox(height: PcSpacing.space4),
          FamilyMemberFullNameField(patientId: widget.patientId, textEditingController: _fullNameController),
          const SizedBox(height: PcSpacing.space4),
          FamilyMemberAgeField(patientId: widget.patientId, textEditingController: _ageController),
          const SizedBox(height: PcSpacing.space4),
          ChoiceField(
            label: l10n.familyMemberSexLabel,
            error: sexError == null ? null : l10n.familyMemberFieldErrorMessage(sexError),
            child: ChoiceChips<Sex>(
              options: Sex.values,
              selected: form.draft.sex,
              labelOf: l10n.sexLabel,
              onTap: familyMemberFormController.toggleSex,
              idPrefix: 'familyMember.sex',
            ),
          ),
          const SizedBox(height: PcSpacing.space4),
          FamilyMemberMobileField(
            patientId: widget.patientId,
            countryCodeController: _countryCodeController,
            mobileController: _mobileController,
          ),
          const SizedBox(height: PcSpacing.space4),
          FamilyMemberAddressField(patientId: widget.patientId, textEditingController: _addressController),
          const SizedBox(height: PcSpacing.space4),
          ChoiceField(
            label: l10n.familyMemberMobilityLabel,
            error: mobilityError == null ? null : l10n.familyMemberFieldErrorMessage(mobilityError),
            child: FamilyMemberMobilityOptions(selected: form.draft.mobility, onTap: familyMemberFormController.toggleMobility),
          ),
          const SizedBox(height: PcSpacing.space4),
          FamilyMemberHealthNotesField(patientId: widget.patientId, textEditingController: _healthNotesController),
          if (failureMessage != null) ...[
            const SizedBox(height: PcSpacing.space4),
            PcBanner.note(message: failureMessage, tone: PcTone.error, icon: const Icon(Icons.error_outline), live: true),
          ],
        ],
      ),
      actions: [
        Semantics(
          identifier: 'familyMember.save',
          child: PcButton(
            label: l10n.familyMemberSave,
            fullWidth: true,
            loading: form.isSaving,
            onPressed: form.canSave ? _saveFamilyMember : null,
          ),
        ),
      ],
    );
  }
}
