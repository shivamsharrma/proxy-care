import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_colors.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/shared/models/sex.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/shared/widgets/input_formatters.dart';
import 'package:proxy_care_client/features/family/domain/rules/age_rule.dart';
import 'package:proxy_care_client/features/family/domain/rules/user_profile_rules.dart';
import 'package:proxy_care_client/features/family/presentation/controllers/user_profile_form_controller.dart';
import 'package:proxy_care_client/features/family/presentation/l10n/family_field_error_messages.dart';
import 'package:proxy_care_client/features/family/presentation/l10n/family_value_labels.dart';
import 'package:proxy_care_client/shared/widgets/choice_field.dart';
import 'package:proxy_care_client/shared/widgets/leave_focus_listener.dart';

class UserProfileFullNameField extends ConsumerWidget {
  const UserProfileFullNameField({super.key, required this.textEditingController});

  final TextEditingController textEditingController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final fullNameError = ref.watch(userProfileFormProvider.select((userProfileFormState) => userProfileFormState.requireValue.fullNameError));
    final userProfileFormController = ref.read(userProfileFormProvider.notifier);
    return LeaveFocusListener(
      onLeave: () => userProfileFormController.leave(UserProfileField.fullName),
      child: Semantics(
        identifier: 'userProfile.fullName',
        child: PcTextField(
          label: l10n.userProfileNameLabel,
          isRequired: true,
          controller: textEditingController,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
          error: fullNameError == null ? null : l10n.userProfileFieldErrorMessage(fullNameError),
          onChanged: userProfileFormController.editFullName,
        ),
      ),
    );
  }
}

/// The age is optional, so its only problem is the range.
class UserProfileAgeField extends ConsumerWidget {
  const UserProfileAgeField({super.key, required this.textEditingController});

  final TextEditingController textEditingController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ageError = ref.watch(userProfileFormProvider.select((userProfileFormState) => userProfileFormState.requireValue.ageError));
    final userProfileFormController = ref.read(userProfileFormProvider.notifier);
    return LeaveFocusListener(
      onLeave: () => userProfileFormController.leave(UserProfileField.age),
      child: Semantics(
        identifier: 'userProfile.age',
        child: PcTextField(
          label: l10n.userProfileAgeLabel,
          controller: textEditingController,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          inputFormatters: PcInputFormatters.digits(maxLength: AgeRule.maxDigits),
          error: ageError == null ? null : l10n.userProfileFieldErrorMessage(ageError),
          onChanged: userProfileFormController.editAge,
        ),
      ),
    );
  }
}

class UserProfileAddressField extends ConsumerWidget {
  const UserProfileAddressField({super.key, required this.textEditingController});

  final TextEditingController textEditingController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final addressError = ref.watch(userProfileFormProvider.select((userProfileFormState) => userProfileFormState.requireValue.addressError));
    final userProfileFormController = ref.read(userProfileFormProvider.notifier);
    return LeaveFocusListener(
      onLeave: () => userProfileFormController.leave(UserProfileField.address),
      child: Semantics(
        identifier: 'userProfile.address',
        child: PcTextField(
          label: l10n.userProfileAddressLabel,
          isRequired: true,
          multiline: true,
          controller: textEditingController,
          inputFormatters: [LengthLimitingTextInputFormatter(UserProfileRules.addressMaxLength)],
          autofillHints: const [AutofillHints.fullStreetAddress],
          error: addressError == null ? null : l10n.userProfileFieldErrorMessage(addressError),
          onChanged: userProfileFormController.editAddress,
        ),
      ),
    );
  }
}

class UserProfileSexField extends ConsumerWidget {
  const UserProfileSexField({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sex = ref.watch(userProfileFormProvider.select((userProfileFormState) => userProfileFormState.requireValue.sex));
    return ChoiceField(
      label: l10n.userProfileSexLabel,
      child: ChoiceChips<Sex>(
        options: Sex.values,
        selected: sex,
        labelOf: l10n.sexLabel,
        onTap: ref.read(userProfileFormProvider.notifier).chooseSex,
        idPrefix: 'userProfile.sex',
      ),
    );
  }
}

/// The number the person signed in with: read-only, with a "Verified"
/// badge.
class UserProfileVerifiedMobileField extends StatelessWidget {
  const UserProfileVerifiedMobileField({super.key, required this.textEditingController});

  final TextEditingController textEditingController;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      identifier: 'userProfile.mobile',
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: PcSpacing.space2,
        children: [
          PcTextField(label: l10n.userProfileMobileLabel, controller: textEditingController, readOnly: true),
          PcStatusBadge(label: l10n.userProfileMobileVerified, tone: PcTone.success),
        ],
      ),
    );
  }
}
