import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/pc_theme.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_colors.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_typography.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/shared/widgets/input_formatters.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/leave_focus_listener.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/load_failed.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/caretaker_onboarding_routes.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/rules/payout_account_rules.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/controllers/payout_account_form_controller.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/widgets/caretaker_labels.dart';

/// C5 Payout account (Caretaker app): holder name, account number twice
/// (obscured, number keypad, paste blocked on the second), IFSC (upper
/// case, looked up) and the read-only bank and branch. Submit for review
/// sends the details for the ₹1 test deposit and opens Under review. Back
/// returns to the checklist (Under review once submitted).
class PayoutAccountScreen extends ConsumerWidget {
  /// Creates the screen.
  const PayoutAccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final form = ref.watch(payoutAccountFormProvider);
    if (form.hasValue) return const _PayoutAccountForm();
    final failed = !form.isLoading && form.hasError;
    return OnboardingScaffold(
      title: l10n.caretakerPayoutTitle,
      onBack: () => context.go(CaretakerOnboardingRoutes.checklist.location()),
      body: failed
          ? LoadFailed(
              message: l10n.caretakerPayoutLoadError,
              retryLabel: l10n.caretakerRetry,
              onRetry: () => ref.invalidate(payoutAccountFormProvider),
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}

class _PayoutAccountForm extends ConsumerStatefulWidget {
  const _PayoutAccountForm();

  @override
  ConsumerState<_PayoutAccountForm> createState() => _PayoutAccountFormState();
}

class _PayoutAccountFormState extends ConsumerState<_PayoutAccountForm> {
  /// Longer than a valid number, so a too-long one shows its error.
  static const _accountNumberInputLimit = PayoutAccountRules.accountNumberMaxLength + 2;

  /// Longer than a valid IFSC, so a too-long one shows its error.
  static const _ifscInputLimit = PayoutAccountRules.ifscLength + 4;

  late final PayoutAccountFormState _initial = ref.read(payoutAccountFormProvider).requireValue;
  late final TextEditingController _holderName = TextEditingController(text: _initial.holderName);
  final TextEditingController _accountNumber = TextEditingController();
  final TextEditingController _confirmNumber = TextEditingController();
  late final TextEditingController _ifsc = TextEditingController(text: _initial.ifsc);
  final TextEditingController _bank = TextEditingController();
  final TextEditingController _branch = TextEditingController();

  @override
  void dispose() {
    // The account numbers leave memory with the screen.
    _accountNumber.clear();
    _confirmNumber.clear();
    for (final controller in [_holderName, _accountNumber, _confirmNumber, _ifsc, _bank, _branch]) {
      controller.dispose();
    }
    super.dispose();
  }

  PayoutAccountFormController get _controller => ref.read(payoutAccountFormProvider.notifier);

  Future<void> _submit() async {
    final submitted = await _controller.submit();
    if (!mounted || !submitted) return;
    context.go(CaretakerOnboardingRoutes.underReview.location());
  }

  void _showBranch(PayoutAccountFormState form) {
    _bank.text = form.branch?.bankName ?? '';
    _branch.text = form.branch?.branch ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final form = ref.watch(payoutAccountFormProvider).requireValue;
    _showBranch(form);
    final submitFailure = form.submitFailure;
    final failureMessage = submitFailure == null ? null : l10n.caretakerSaveFailure(submitFailure);
    return OnboardingScaffold(
      title: l10n.caretakerPayoutTitle,
      onBack: () => context.go(CaretakerOnboardingRoutes.checklist.location()),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.caretakerPayoutHeading, style: PcTypeScale.h2.copyWith(color: context.pc.colors.text)),
          const SizedBox(height: PcSpacing.space6),
          _holderNameField(l10n, form),
          const SizedBox(height: PcSpacing.space4),
          _accountNumberField(l10n, form),
          const SizedBox(height: PcSpacing.space4),
          _confirmNumberField(l10n, form),
          const SizedBox(height: PcSpacing.space4),
          _ifscField(l10n, form),
          const SizedBox(height: PcSpacing.space4),
          Semantics(
            identifier: 'payoutAccount.bank',
            child: PcTextField(label: l10n.caretakerPayoutBankLabel, controller: _bank, readOnly: true),
          ),
          const SizedBox(height: PcSpacing.space4),
          Semantics(
            identifier: 'payoutAccount.branch',
            child: PcTextField(label: l10n.caretakerPayoutBranchLabel, controller: _branch, readOnly: true),
          ),
          const SizedBox(height: PcSpacing.space4),
          PcBanner.note(message: l10n.caretakerPayoutDepositNote, icon: const Icon(Icons.info_outline)),
          if (failureMessage != null) ...[
            const SizedBox(height: PcSpacing.space4),
            PcBanner.note(message: failureMessage, tone: PcTone.error, icon: const Icon(Icons.error_outline), live: true),
          ],
        ],
      ),
      actions: [
        Semantics(
          identifier: 'payoutAccount.submit',
          child: PcButton(
            label: l10n.caretakerPayoutSubmit,
            fullWidth: true,
            loading: form.isSubmitting,
            onPressed: form.canSubmit ? _submit : null,
          ),
        ),
      ],
    );
  }

  Widget _holderNameField(AppLocalizations l10n, PayoutAccountFormState form) {
    final problem = form.holderNameError;
    return LeaveFocusListener(
      onLeave: () => _controller.leave(PayoutField.holderName),
      child: Semantics(
        identifier: 'payoutAccount.holderName',
        child: PcTextField(
          label: l10n.caretakerPayoutHolderLabel,
          isRequired: true,
          controller: _holderName,
          textInputAction: TextInputAction.next,
          error: problem == null
              ? null
              : l10n.caretakerNameProblem(
                  problem,
                  missing: l10n.caretakerPayoutHolderMissing,
                  minLength: PayoutAccountRules.nameMinLength,
                  maxLength: PayoutAccountRules.nameMaxLength,
                ),
          onChanged: _controller.editHolderName,
        ),
      ),
    );
  }

  Widget _accountNumberField(AppLocalizations l10n, PayoutAccountFormState form) {
    return LeaveFocusListener(
      onLeave: () => _controller.leave(PayoutField.accountNumber),
      child: Semantics(
        identifier: 'payoutAccount.accountNumber',
        child: PcTextField(
          label: l10n.caretakerPayoutAccountLabel,
          isRequired: true,
          controller: _accountNumber,
          obscureText: true,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          inputFormatters: PcInputFormatters.digits(maxLength: _accountNumberInputLimit),
          error: switch (form.accountNumberError) {
            null => null,
            AccountNumberProblem.missing => l10n.caretakerPayoutAccountMissing,
            AccountNumberProblem.invalid => l10n.caretakerPayoutAccountInvalid,
          },
          onChanged: _controller.editAccountNumber,
        ),
      ),
    );
  }

  Widget _confirmNumberField(AppLocalizations l10n, PayoutAccountFormState form) {
    return LeaveFocusListener(
      onLeave: () => _controller.leave(PayoutField.confirmNumber),
      child: Semantics(
        identifier: 'payoutAccount.confirmNumber',
        child: PcTextField(
          label: l10n.caretakerPayoutConfirmLabel,
          isRequired: true,
          controller: _confirmNumber,
          obscureText: true,
          allowPaste: false,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          inputFormatters: PcInputFormatters.digits(maxLength: _accountNumberInputLimit),
          error: switch (form.confirmNumberError) {
            null => null,
            ConfirmAccountNumberProblem.missing => l10n.caretakerPayoutConfirmMissing,
            ConfirmAccountNumberProblem.mismatch => l10n.caretakerPayoutConfirmMismatch,
          },
          onChanged: _controller.editConfirmNumber,
        ),
      ),
    );
  }

  Widget _ifscField(AppLocalizations l10n, PayoutAccountFormState form) {
    return LeaveFocusListener(
      onLeave: () => _controller.leave(PayoutField.ifsc),
      child: Semantics(
        identifier: 'payoutAccount.ifsc',
        child: PcTextField(
          label: l10n.caretakerPayoutIfscLabel,
          isRequired: true,
          controller: _ifsc,
          textInputAction: TextInputAction.done,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
            PcInputFormatters.upperCase,
            LengthLimitingTextInputFormatter(_ifscInputLimit),
          ],
          trailing: form.lookup == IfscLookup.loading ? _LookupIndicator(label: l10n.a11yCaretakerIfscLookup) : null,
          error: _ifscErrorOf(l10n, form),
          onChanged: (value) async {
            await _controller.editIfsc(value);
          },
        ),
      ),
    );
  }

  static String? _ifscErrorOf(AppLocalizations l10n, PayoutAccountFormState form) => switch (form.ifscError) {
    IfscProblem.missing => l10n.caretakerPayoutIfscMissing,
    IfscProblem.invalid => l10n.caretakerPayoutIfscInvalid,
    null => switch (form.lookup) {
      IfscLookup.notFound => l10n.caretakerPayoutIfscNotFound,
      IfscLookup.failed => l10n.caretakerPayoutIfscLookupFailed,
      IfscLookup.idle || IfscLookup.loading || IfscLookup.found => null,
    },
  };
}

/// The small spinner in the IFSC field while it is looked up.
class _LookupIndicator extends StatelessWidget {
  const _LookupIndicator({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      liveRegion: true,
      child: const CircularProgressIndicator(strokeWidth: 2),
    );
  }
}
