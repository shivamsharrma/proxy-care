/// The message a Basic information field shows, chosen by the form
/// controller; the widget only looks up its words.
enum BasicInformationFieldError {
  fullNameMissing,
  fullNameTooShort,
  fullNameTooLong,
  fullNameInvalidCharacters,
  ageMissing,
  ageUnderage,
  ageOutOfRange,
  emailMissing,
  emailInvalid,
  emailInUse,
  addressMissing,
}
