/// The message a Payout account field shows, chosen by the form controller;
/// the widget only looks up its words.
enum PayoutAccountFieldError {
  holderNameMissing,
  holderNameTooShort,
  holderNameTooLong,
  holderNameInvalidCharacters,
  accountNumberMissing,
  accountNumberInvalid,
  confirmNumberMissing,
  confirmNumberMismatch,
  ifscMissing,
  ifscInvalid,
  ifscNotFound,
  ifscLookupFailed,
}
