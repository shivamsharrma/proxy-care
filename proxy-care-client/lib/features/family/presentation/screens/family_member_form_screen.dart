import 'package:flutter/services.dart';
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
import 'package:proxy_care_client/shared/widgets/input_formatters.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:proxy_care_client/features/family/domain/entities/mobility_category.dart';
import 'package:proxy_care_client/features/family/domain/entities/relation.dart';
import 'package:proxy_care_client/features/family/domain/rules/age_rule.dart';
import 'package:proxy_care_client/features/family/domain/rules/patient_rules.dart';
import 'package:proxy_care_client/features/family/family_routes.dart';
import 'package:proxy_care_client/features/family/presentation/controllers/family_member_form_controller.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/choice_field.dart';
import 'package:proxy_care_client/features/family/presentation/widgets/family_labels.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/leave_focus_listener.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/load_failed.dart';

/// 05 Add family member (User app): a new member, or the linked member
/// [patientId] pre-filled for editing. Save family member saves and opens
/// Family linked.
///
/// Back: while editing, or adding another member, to Family linked
/// (discarding the changes); while adding the first member, to User
/// profile.
class FamilyMemberFormScreen extends ConsumerWidget {
  /// Creates the screen; [patientId] edits that member, null adds one.
  const FamilyMemberFormScreen({super.key, this.patientId});

  /// The member to edit; null adds a new one.
  final String? patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = familyMemberFormProvider(patientId);
    final form = ref.watch(provider);
    if (form.hasValue) return _FamilyMemberForm(patientId: patientId);
    final failed = !form.isLoading && form.hasError;
    return OnboardingScaffold(
      title: patientId == null ? l10n.familyMemberAddTitle : l10n.familyMemberEditTitle,
      onBack: () => context.go(patientId == null ? FamilyRoutes.profile.location() : FamilyRoutes.familyLinked.location()),
      body: failed
          ? LoadFailed(
              message: l10n.familyMemberLoadError,
              retryLabel: l10n.familyMemberRetry,
              onRetry: () => ref.invalidate(provider),
            )
          : const Center(child: CircularProgressIndicator()),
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
  late final FamilyMemberFormState _initial = ref.read(familyMemberFormProvider(widget.patientId)).requireValue;
  late final TextEditingController _fullName = TextEditingController(text: _initial.fullName);
  late final TextEditingController _age = TextEditingController(text: _initial.age);
  late final TextEditingController _countryCode = TextEditingController(text: IndianMobileNumber.countryCode);
  late final TextEditingController _mobile = TextEditingController(text: _initial.mobile);
  late final TextEditingController _address = TextEditingController(text: _initial.address);
  late final TextEditingController _healthNotes = TextEditingController(text: _initial.healthNotes);

  @override
  void dispose() {
    for (final controller in [_fullName, _age, _countryCode, _mobile, _address, _healthNotes]) {
      controller.dispose();
    }
    super.dispose();
  }

  FamilyMemberFormController get _controller => ref.read(familyMemberFormProvider(widget.patientId).notifier);

  Future<void> _save() async {
    final saved = await _controller.save();
    if (!mounted || !saved) return;
    context.go(FamilyRoutes.familyLinked.location());
  }

  void _back(FamilyMemberFormState form) {
    final toList = form.isEditing || form.hasFamilyMember;
    context.go(toList ? FamilyRoutes.familyLinked.location() : FamilyRoutes.profile.location());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final form = ref.watch(familyMemberFormProvider(widget.patientId)).requireValue;
    final saveFailure = form.saveFailure;
    final failureMessage = saveFailure == null ? null : l10n.saveFailureMessage(saveFailure);
    return OnboardingScaffold(
      title: form.isEditing ? l10n.familyMemberEditTitle : l10n.familyMemberAddTitle,
      onBack: () => _back(form),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.familyMemberHeading, style: PcTypeScale.h2.copyWith(color: context.pc.colors.text)),
          const SizedBox(height: PcSpacing.space6),
          ChoiceField(
            label: l10n.familyMemberRelationLabel,
            error: form.showsRelationMissing ? l10n.familyMemberRelationMissing : null,
            child: ChoiceChips<Relation>(
              options: Relation.values,
              selected: form.relation,
              labelOf: l10n.relationLabel,
              onTap: _controller.toggleRelation,
              idPrefix: 'familyMember.relation',
            ),
          ),
          const SizedBox(height: PcSpacing.space4),
          _fullNameField(l10n, form),
          const SizedBox(height: PcSpacing.space4),
          _ageField(l10n, form),
          const SizedBox(height: PcSpacing.space4),
          ChoiceField(
            label: l10n.familyMemberSexLabel,
            error: form.showsSexMissing ? l10n.familyMemberSexMissing : null,
            child: ChoiceChips<Sex>(
              options: Sex.values,
              selected: form.sex,
              labelOf: l10n.sexLabel,
              onTap: _controller.toggleSex,
              idPrefix: 'familyMember.sex',
            ),
          ),
          const SizedBox(height: PcSpacing.space4),
          _mobileField(l10n, form),
          const SizedBox(height: PcSpacing.space4),
          _addressField(l10n, form),
          const SizedBox(height: PcSpacing.space4),
          ChoiceField(
            label: l10n.familyMemberMobilityLabel,
            error: form.showsMobilityMissing ? l10n.familyMemberMobilityMissing : null,
            child: _MobilityOptions(selected: form.mobility, onTap: _controller.toggleMobility),
          ),
          const SizedBox(height: PcSpacing.space4),
          _healthNotesField(l10n, form),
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
            onPressed: form.canSave ? _save : null,
          ),
        ),
      ],
    );
  }

  Widget _fullNameField(AppLocalizations l10n, FamilyMemberFormState form) {
    final problem = form.fullNameError;
    return LeaveFocusListener(
      onLeave: () => _controller.leave(FamilyMemberField.fullName),
      child: Semantics(
        identifier: 'familyMember.fullName',
        child: PcTextField(
          label: l10n.familyMemberNameLabel,
          isRequired: true,
          controller: _fullName,
          textInputAction: TextInputAction.next,
          error: problem == null
              ? null
              : l10n.nameProblemMessage(
                  problem,
                  missing: l10n.familyMemberNameMissing,
                  minLength: PatientRules.nameMinLength,
                  maxLength: PatientRules.nameMaxLength,
                ),
          onChanged: _controller.editFullName,
        ),
      ),
    );
  }

  Widget _ageField(AppLocalizations l10n, FamilyMemberFormState form) {
    final problem = form.ageError;
    return LeaveFocusListener(
      onLeave: () => _controller.leave(FamilyMemberField.age),
      child: Semantics(
        identifier: 'familyMember.age',
        child: PcTextField(
          label: l10n.familyMemberAgeLabel,
          isRequired: true,
          controller: _age,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          inputFormatters: PcInputFormatters.digits(maxLength: AgeRule.maxDigits),
          error: problem == null ? null : l10n.ageProblemMessage(problem, PatientRules.age, missing: l10n.familyMemberAgeMissing),
          onChanged: _controller.editAge,
        ),
      ),
    );
  }

  Widget _mobileField(AppLocalizations l10n, FamilyMemberFormState form) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: PcTextField(label: l10n.mobileNumberCountryCodeLabel, controller: _countryCode, readOnly: true),
        ),
        const SizedBox(width: PcSpacing.space3),
        Expanded(
          flex: 3,
          child: LeaveFocusListener(
            onLeave: () => _controller.leave(FamilyMemberField.mobile),
            child: Semantics(
              identifier: 'familyMember.mobile',
              child: PcTextField(
                label: l10n.familyMemberMobileLabel,
                controller: _mobile,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                inputFormatters: PcInputFormatters.digits(maxLength: IndianMobileNumber.length),
                helper: l10n.familyMemberMobileHelper,
                error: form.showsMobileInvalid ? l10n.familyMemberMobileInvalid : null,
                onChanged: _controller.editMobile,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _addressField(AppLocalizations l10n, FamilyMemberFormState form) {
    return LeaveFocusListener(
      onLeave: () => _controller.leave(FamilyMemberField.address),
      child: Semantics(
        identifier: 'familyMember.address',
        child: PcTextField(
          label: l10n.familyMemberAddressLabel,
          isRequired: true,
          multiline: true,
          controller: _address,
          inputFormatters: [LengthLimitingTextInputFormatter(PatientRules.addressMaxLength)],
          error: form.showsAddressMissing ? l10n.familyMemberAddressMissing : null,
          onChanged: _controller.editAddress,
        ),
      ),
    );
  }

  Widget _healthNotesField(AppLocalizations l10n, FamilyMemberFormState form) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Semantics(
          identifier: 'familyMember.healthNotes',
          child: PcTextField(
            label: l10n.familyMemberHealthNotesLabel,
            multiline: true,
            controller: _healthNotes,
            inputFormatters: [LengthLimitingTextInputFormatter(PatientRules.healthNotesMaxLength)],
            helper: l10n.familyMemberHealthNotesHelper,
            onChanged: _controller.editHealthNotes,
          ),
        ),
        const SizedBox(height: PcSpacing.space1),
        PcTag(label: l10n.familyMemberHealthNotesCounter(form.healthNotes.characters.length, PatientRules.healthNotesMaxLength)),
      ],
    );
  }
}

/// The three mobility options as radio cards, 8px apart.
class _MobilityOptions extends StatelessWidget {
  const _MobilityOptions({required this.selected, required this.onTap});

  final MobilityCategory? selected;

  final ValueChanged<MobilityCategory> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        for (final category in MobilityCategory.values) ...[
          if (category != MobilityCategory.values.first) const SizedBox(height: PcSpacing.space2),
          Semantics(
            identifier: 'familyMember.mobility.${category.name}',
            child: PcSelectionCard(
              title: l10n.mobilityLabel(category),
              selected: category == selected,
              onTap: () => onTap(category),
            ),
          ),
        ],
      ],
    );
  }
}
