import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/pc_theme.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_colors.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_typography.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/load_failed.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/caretaker_onboarding_routes.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/controllers/payout_account_form_controller.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/l10n/caretaker_failure_messages.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/widgets/payout_account_fields.dart';

/// C5 Payout account (Caretaker app): holder name, account number twice
/// (obscured, number keypad, paste blocked on the second), IFSC (upper
/// case, looked up) and the read-only bank and branch. Submit for review
/// sends the details for the ₹1 test deposit and opens Under review. Back
/// returns to the checklist (Under review once submitted).
class PayoutAccountScreen extends ConsumerWidget {
  const PayoutAccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    OnboardingScaffold scaffoldOf(Widget body) => OnboardingScaffold(
      title: l10n.caretakerPayoutTitle,
      onBack: () => context.go(CaretakerOnboardingRoutes.checklist.location()),
      body: body,
    );
    return ref
        .watch(payoutAccountFormProvider)
        .when(
          data: (_) => const _PayoutAccountForm(),
          loading: () => scaffoldOf(const Center(child: CircularProgressIndicator())),
          error: (_, _) => scaffoldOf(
            LoadFailed(
              message: l10n.caretakerPayoutLoadError,
              retryLabel: l10n.caretakerRetry,
              onRetry: () => ref.invalidate(payoutAccountFormProvider),
            ),
          ),
        );
  }
}

class _PayoutAccountForm extends ConsumerStatefulWidget {
  const _PayoutAccountForm();

  @override
  ConsumerState<_PayoutAccountForm> createState() => _PayoutAccountFormState();
}

class _PayoutAccountFormState extends ConsumerState<_PayoutAccountForm> {
  late final PayoutAccountFormState _initialFormState = ref.read(payoutAccountFormProvider).requireValue;
  late final TextEditingController _holderNameController = TextEditingController(text: _initialFormState.draft.holderName);
  final TextEditingController _accountNumberController = TextEditingController();
  final TextEditingController _confirmNumberController = TextEditingController();
  late final TextEditingController _ifscController = TextEditingController(text: _initialFormState.draft.ifsc);
  late final TextEditingController _bankController = TextEditingController(text: _initialFormState.bankBranch?.bankName ?? '');
  late final TextEditingController _branchController = TextEditingController(text: _initialFormState.bankBranch?.branch ?? '');

  @override
  void initState() {
    super.initState();
    ref.listenManual(payoutAccountFormProvider.select((form) => form.requireValue.bankBranch), (_, bankBranch) {
      _bankController.text = bankBranch?.bankName ?? '';
      _branchController.text = bankBranch?.branch ?? '';
    });
  }

  @override
  void dispose() {
    // The account numbers leave memory with the screen.
    _accountNumberController.clear();
    _confirmNumberController.clear();
    for (final textEditingController in [
      _holderNameController,
      _accountNumberController,
      _confirmNumberController,
      _ifscController,
      _bankController,
      _branchController,
    ]) {
      textEditingController.dispose();
    }
    super.dispose();
  }

  Future<void> _submitPayoutAccount() async {
    final isSubmitted = await ref.read(payoutAccountFormProvider.notifier).submit();
    if (!mounted || !isSubmitted) return;
    context.go(CaretakerOnboardingRoutes.underReview.location());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final form = ref.watch(payoutAccountFormProvider).requireValue;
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
          PayoutHolderNameField(textEditingController: _holderNameController),
          const SizedBox(height: PcSpacing.space4),
          PayoutAccountNumberField(textEditingController: _accountNumberController),
          const SizedBox(height: PcSpacing.space4),
          PayoutConfirmNumberField(textEditingController: _confirmNumberController),
          const SizedBox(height: PcSpacing.space4),
          PayoutIfscField(textEditingController: _ifscController),
          const SizedBox(height: PcSpacing.space4),
          Semantics(
            identifier: 'payoutAccount.bank',
            child: PcTextField(label: l10n.caretakerPayoutBankLabel, controller: _bankController, readOnly: true),
          ),
          const SizedBox(height: PcSpacing.space4),
          Semantics(
            identifier: 'payoutAccount.branch',
            child: PcTextField(label: l10n.caretakerPayoutBranchLabel, controller: _branchController, readOnly: true),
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
            onPressed: form.canSubmit ? _submitPayoutAccount : null,
          ),
        ),
      ],
    );
  }
}
