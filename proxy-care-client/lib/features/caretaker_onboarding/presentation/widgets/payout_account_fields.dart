import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/shared/widgets/input_formatters.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/rules/payout_account_rules.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/controllers/payout_account_form_controller.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/l10n/caretaker_field_error_messages.dart';
import 'package:proxy_care_client/shared/widgets/leave_focus_listener.dart';

/// Longer than a valid number, so a too-long one shows its error.
const _accountNumberInputLimit = PayoutAccountRules.accountNumberMaxLength + 2;

/// Longer than a valid IFSC, so a too-long one shows its error.
const _ifscInputLimit = PayoutAccountRules.ifscLength + 4;

class PayoutHolderNameField extends ConsumerWidget {
  const PayoutHolderNameField({super.key, required this.textEditingController});

  final TextEditingController textEditingController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final holderNameError = ref.watch(payoutAccountFormProvider.select((payoutAccountFormState) => payoutAccountFormState.requireValue.holderNameError));
    final payoutAccountFormController = ref.read(payoutAccountFormProvider.notifier);
    return LeaveFocusListener(
      onLeave: () => payoutAccountFormController.leave(PayoutField.holderName),
      child: Semantics(
        identifier: 'payoutAccount.holderName',
        child: PcTextField(
          label: l10n.caretakerPayoutHolderLabel,
          isRequired: true,
          controller: textEditingController,
          textInputAction: TextInputAction.next,
          error: holderNameError == null ? null : l10n.payoutAccountFieldErrorMessage(holderNameError),
          onChanged: payoutAccountFormController.editHolderName,
        ),
      ),
    );
  }
}

class PayoutAccountNumberField extends ConsumerWidget {
  const PayoutAccountNumberField({super.key, required this.textEditingController});

  final TextEditingController textEditingController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final accountNumberError = ref.watch(payoutAccountFormProvider.select((payoutAccountFormState) => payoutAccountFormState.requireValue.accountNumberError));
    final payoutAccountFormController = ref.read(payoutAccountFormProvider.notifier);
    return LeaveFocusListener(
      onLeave: () => payoutAccountFormController.leave(PayoutField.accountNumber),
      child: Semantics(
        identifier: 'payoutAccount.accountNumber',
        child: PcTextField(
          label: l10n.caretakerPayoutAccountLabel,
          isRequired: true,
          controller: textEditingController,
          obscureText: true,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          inputFormatters: PcInputFormatters.digits(maxLength: _accountNumberInputLimit),
          error: accountNumberError == null ? null : l10n.payoutAccountFieldErrorMessage(accountNumberError),
          onChanged: payoutAccountFormController.editAccountNumber,
        ),
      ),
    );
  }
}

/// Paste is blocked so the number is typed twice.
class PayoutConfirmNumberField extends ConsumerWidget {
  const PayoutConfirmNumberField({super.key, required this.textEditingController});

  final TextEditingController textEditingController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final confirmNumberError = ref.watch(payoutAccountFormProvider.select((payoutAccountFormState) => payoutAccountFormState.requireValue.confirmNumberError));
    final payoutAccountFormController = ref.read(payoutAccountFormProvider.notifier);
    return LeaveFocusListener(
      onLeave: () => payoutAccountFormController.leave(PayoutField.confirmNumber),
      child: Semantics(
        identifier: 'payoutAccount.confirmNumber',
        child: PcTextField(
          label: l10n.caretakerPayoutConfirmLabel,
          isRequired: true,
          controller: textEditingController,
          obscureText: true,
          allowPaste: false,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          inputFormatters: PcInputFormatters.digits(maxLength: _accountNumberInputLimit),
          error: confirmNumberError == null ? null : l10n.payoutAccountFieldErrorMessage(confirmNumberError),
          onChanged: payoutAccountFormController.editConfirmNumber,
        ),
      ),
    );
  }
}

class PayoutIfscField extends ConsumerWidget {
  const PayoutIfscField({super.key, required this.textEditingController});

  final TextEditingController textEditingController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ifscError = ref.watch(payoutAccountFormProvider.select((payoutAccountFormState) => payoutAccountFormState.requireValue.ifscError));
    final ifscLookup = ref.watch(payoutAccountFormProvider.select((payoutAccountFormState) => payoutAccountFormState.requireValue.ifscLookup));
    final payoutAccountFormController = ref.read(payoutAccountFormProvider.notifier);
    return LeaveFocusListener(
      onLeave: () => payoutAccountFormController.leave(PayoutField.ifsc),
      child: Semantics(
        identifier: 'payoutAccount.ifsc',
        child: PcTextField(
          label: l10n.caretakerPayoutIfscLabel,
          isRequired: true,
          controller: textEditingController,
          textInputAction: TextInputAction.done,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
            PcInputFormatters.upperCase,
            LengthLimitingTextInputFormatter(_ifscInputLimit),
          ],
          trailing: ifscLookup == IfscLookup.loading ? _IfscLookupIndicator(label: l10n.a11yCaretakerIfscLookup) : null,
          error: ifscError == null ? null : l10n.payoutAccountFieldErrorMessage(ifscError),
          onChanged: payoutAccountFormController.editIfsc,
        ),
      ),
    );
  }
}

/// The small spinner in the IFSC field while it is looked up.
class _IfscLookupIndicator extends StatelessWidget {
  const _IfscLookupIndicator({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(label: label, liveRegion: true, child: const CircularProgressIndicator(strokeWidth: 2));
  }
}

/// The bank and branch found for the IFSC: shown, never edited.
class PayoutBankField extends StatelessWidget {
  const PayoutBankField({super.key, required this.textEditingController});

  final TextEditingController textEditingController;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      identifier: 'payoutAccount.bank',
      child: PcTextField(label: AppLocalizations.of(context).caretakerPayoutBankLabel, controller: textEditingController, readOnly: true),
    );
  }
}

class PayoutBranchField extends StatelessWidget {
  const PayoutBranchField({super.key, required this.textEditingController});

  final TextEditingController textEditingController;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      identifier: 'payoutAccount.branch',
      child: PcTextField(label: AppLocalizations.of(context).caretakerPayoutBranchLabel, controller: textEditingController, readOnly: true),
    );
  }
}
