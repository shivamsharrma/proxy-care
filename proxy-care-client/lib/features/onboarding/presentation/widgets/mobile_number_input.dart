import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/shared/models/indian_mobile_number.dart';
import 'package:proxy_care_client/shared/widgets/design_system.dart';
import 'package:proxy_care_client/shared/widgets/input_formatters.dart';

/// The fixed +91 country code beside the 10-digit mobile number field.
class MobileNumberInput extends StatelessWidget {
  const MobileNumberInput({
    super.key,
    required this.countryCodeController,
    required this.digitsController,
    required this.onChanged,
    required this.onSubmitted,
    this.error,
  });

  final TextEditingController countryCodeController;
  final TextEditingController digitsController;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;

  /// The inline error, or null.
  final String? error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: PcSpacing.space3,
      children: [
        Expanded(
          child: PcTextField(label: l10n.mobileNumberCountryCodeLabel, controller: countryCodeController, readOnly: true),
        ),
        Expanded(
          flex: 3,
          child: Semantics(
            identifier: 'mobileNumber.field',
            child: PcTextField(
              label: l10n.mobileNumberFieldLabel,
              controller: digitsController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: PcInputFormatters.digits(maxLength: IndianMobileNumber.length),
              autofillHints: const [AutofillHints.telephoneNumberNational],
              error: error,
              onChanged: onChanged,
              onSubmitted: (_) => onSubmitted(),
            ),
          ),
        ),
      ],
    );
  }
}
