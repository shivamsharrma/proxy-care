import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/shared/models/indian_mobile_number.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/shared/widgets/input_formatters.dart';
import 'package:proxy_care_client/features/family/domain/enums/mobility_category.dart';
import 'package:proxy_care_client/features/family/domain/rules/age_rule.dart';
import 'package:proxy_care_client/features/family/domain/rules/patient_rules.dart';
import 'package:proxy_care_client/features/family/presentation/controllers/family_member_form_controller.dart';
import 'package:proxy_care_client/features/family/presentation/l10n/family_value_labels.dart';
import 'package:proxy_care_client/features/family/presentation/l10n/family_field_error_messages.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/leave_focus_listener.dart';

/// [patientId] selects the form's state: the member being edited, or null
/// for a new one.
class FamilyMemberFullNameField extends ConsumerWidget {
  const FamilyMemberFullNameField({super.key, required this.patientId, required this.textEditingController});

  final String? patientId;
  final TextEditingController textEditingController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = familyMemberFormProvider(patientId);
    final fullNameError = ref.watch(provider.select((form) => form.requireValue.fullNameError));
    final familyMemberFormController = ref.read(provider.notifier);
    return LeaveFocusListener(
      onLeave: () => familyMemberFormController.leave(FamilyMemberField.fullName),
      child: Semantics(
        identifier: 'familyMember.fullName',
        child: PcTextField(
          label: l10n.familyMemberNameLabel,
          isRequired: true,
          controller: textEditingController,
          textInputAction: TextInputAction.next,
          error: fullNameError == null ? null : l10n.familyMemberFieldErrorMessage(fullNameError),
          onChanged: familyMemberFormController.editFullName,
        ),
      ),
    );
  }
}

class FamilyMemberAgeField extends ConsumerWidget {
  const FamilyMemberAgeField({super.key, required this.patientId, required this.textEditingController});

  final String? patientId;
  final TextEditingController textEditingController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = familyMemberFormProvider(patientId);
    final ageError = ref.watch(provider.select((form) => form.requireValue.ageError));
    final familyMemberFormController = ref.read(provider.notifier);
    return LeaveFocusListener(
      onLeave: () => familyMemberFormController.leave(FamilyMemberField.age),
      child: Semantics(
        identifier: 'familyMember.age',
        child: PcTextField(
          label: l10n.familyMemberAgeLabel,
          isRequired: true,
          controller: textEditingController,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          inputFormatters: PcInputFormatters.digits(maxLength: AgeRule.maxDigits),
          error: ageError == null ? null : l10n.familyMemberFieldErrorMessage(ageError),
          onChanged: familyMemberFormController.editAge,
        ),
      ),
    );
  }
}

class FamilyMemberMobileField extends ConsumerWidget {
  const FamilyMemberMobileField({
    super.key,
    required this.patientId,
    required this.countryCodeController,
    required this.mobileController,
  });

  final String? patientId;
  final TextEditingController countryCodeController;
  final TextEditingController mobileController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = familyMemberFormProvider(patientId);
    final mobileError = ref.watch(provider.select((form) => form.requireValue.mobileError));
    final familyMemberFormController = ref.read(provider.notifier);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: PcTextField(label: l10n.mobileNumberCountryCodeLabel, controller: countryCodeController, readOnly: true),
        ),
        const SizedBox(width: PcSpacing.space3),
        Expanded(
          flex: 3,
          child: LeaveFocusListener(
            onLeave: () => familyMemberFormController.leave(FamilyMemberField.mobile),
            child: Semantics(
              identifier: 'familyMember.mobile',
              child: PcTextField(
                label: l10n.familyMemberMobileLabel,
                controller: mobileController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                inputFormatters: PcInputFormatters.digits(maxLength: IndianMobileNumber.length),
                helper: l10n.familyMemberMobileHelper,
                error: mobileError == null ? null : l10n.familyMemberFieldErrorMessage(mobileError),
                onChanged: familyMemberFormController.editMobile,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class FamilyMemberAddressField extends ConsumerWidget {
  const FamilyMemberAddressField({super.key, required this.patientId, required this.textEditingController});

  final String? patientId;
  final TextEditingController textEditingController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = familyMemberFormProvider(patientId);
    final addressError = ref.watch(provider.select((form) => form.requireValue.addressError));
    final familyMemberFormController = ref.read(provider.notifier);
    return LeaveFocusListener(
      onLeave: () => familyMemberFormController.leave(FamilyMemberField.address),
      child: Semantics(
        identifier: 'familyMember.address',
        child: PcTextField(
          label: l10n.familyMemberAddressLabel,
          isRequired: true,
          multiline: true,
          controller: textEditingController,
          inputFormatters: [LengthLimitingTextInputFormatter(PatientRules.addressMaxLength)],
          error: addressError == null ? null : l10n.familyMemberFieldErrorMessage(addressError),
          onChanged: familyMemberFormController.editAddress,
        ),
      ),
    );
  }
}

class FamilyMemberHealthNotesField extends ConsumerWidget {
  const FamilyMemberHealthNotesField({super.key, required this.patientId, required this.textEditingController});

  final String? patientId;
  final TextEditingController textEditingController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = familyMemberFormProvider(patientId);
    final healthNotesLength = ref.watch(provider.select((form) => form.requireValue.draft.healthNotes.characters.length));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Semantics(
          identifier: 'familyMember.healthNotes',
          child: PcTextField(
            label: l10n.familyMemberHealthNotesLabel,
            multiline: true,
            controller: textEditingController,
            inputFormatters: [LengthLimitingTextInputFormatter(PatientRules.healthNotesMaxLength)],
            helper: l10n.familyMemberHealthNotesHelper,
            onChanged: ref.read(provider.notifier).editHealthNotes,
          ),
        ),
        const SizedBox(height: PcSpacing.space1),
        PcTag(label: l10n.familyMemberHealthNotesCounter(healthNotesLength, PatientRules.healthNotesMaxLength)),
      ],
    );
  }
}

/// The three mobility options as radio cards, 8px apart.
class FamilyMemberMobilityOptions extends StatelessWidget {
  const FamilyMemberMobilityOptions({super.key, required this.selected, required this.onTap});

  final MobilityCategory? selected;

  final ValueChanged<MobilityCategory> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        for (final mobilityCategory in MobilityCategory.values) ...[
          if (mobilityCategory != MobilityCategory.values.first) const SizedBox(height: PcSpacing.space2),
          Semantics(
            identifier: 'familyMember.mobility.${mobilityCategory.name}',
            child: PcSelectionCard(
              title: l10n.mobilityLabel(mobilityCategory),
              selected: mobilityCategory == selected,
              onTap: () => onTap(mobilityCategory),
            ),
          ),
        ],
      ],
    );
  }
}
