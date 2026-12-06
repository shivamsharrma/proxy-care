import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/rules/basic_information_rules.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/rules/payout_account_rules.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/models/basic_information_field_error.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/presentation/models/payout_account_field_error.dart';

/// The words the caretaker forms show under a field.
extension CaretakerFieldErrorMessages on AppLocalizations {
  /// The words for what a Basic information field shows.
  String basicInformationFieldErrorMessage(BasicInformationFieldError error) => switch (error) {
    BasicInformationFieldError.fullNameMissing => caretakerBasicInfoNameMissing,
    BasicInformationFieldError.fullNameTooShort => familyNameTooShort(BasicInformationRules.nameMinLength),
    BasicInformationFieldError.fullNameTooLong => familyNameTooLong(BasicInformationRules.nameMaxLength),
    BasicInformationFieldError.fullNameInvalidCharacters => familyNameInvalid,
    BasicInformationFieldError.ageMissing => caretakerBasicInfoAgeMissing,
    BasicInformationFieldError.ageUnderage => caretakerBasicInfoAgeUnderage,
    BasicInformationFieldError.ageOutOfRange => familyAgeOutOfRange(BasicInformationRules.minAge, BasicInformationRules.maxAge),
    BasicInformationFieldError.emailMissing => caretakerBasicInfoEmailMissing,
    BasicInformationFieldError.emailInvalid => caretakerBasicInfoEmailInvalid,
    BasicInformationFieldError.emailInUse => caretakerBasicInfoEmailInUse,
    BasicInformationFieldError.addressMissing => caretakerBasicInfoAddressMissing,
  };

  /// The words for what a Payout account field shows.
  String payoutAccountFieldErrorMessage(PayoutAccountFieldError error) => switch (error) {
    PayoutAccountFieldError.holderNameMissing => caretakerPayoutHolderMissing,
    PayoutAccountFieldError.holderNameTooShort => familyNameTooShort(PayoutAccountRules.nameMinLength),
    PayoutAccountFieldError.holderNameTooLong => familyNameTooLong(PayoutAccountRules.nameMaxLength),
    PayoutAccountFieldError.holderNameInvalidCharacters => familyNameInvalid,
    PayoutAccountFieldError.accountNumberMissing => caretakerPayoutAccountMissing,
    PayoutAccountFieldError.accountNumberInvalid => caretakerPayoutAccountInvalid,
    PayoutAccountFieldError.confirmNumberMissing => caretakerPayoutConfirmMissing,
    PayoutAccountFieldError.confirmNumberMismatch => caretakerPayoutConfirmMismatch,
    PayoutAccountFieldError.ifscMissing => caretakerPayoutIfscMissing,
    PayoutAccountFieldError.ifscInvalid => caretakerPayoutIfscInvalid,
    PayoutAccountFieldError.ifscNotFound => caretakerPayoutIfscNotFound,
    PayoutAccountFieldError.ifscLookupFailed => caretakerPayoutIfscLookupFailed,
  };
}
