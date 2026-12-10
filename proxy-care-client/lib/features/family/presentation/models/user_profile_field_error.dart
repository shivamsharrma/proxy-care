/// The message a User profile field shows, chosen by the form controller;
/// the widget only looks up its words.
enum UserProfileFieldError {
  fullNameMissing,
  fullNameTooShort,
  fullNameTooLong,
  fullNameInvalidCharacters,
  ageOutOfRange,
  addressMissing,
}
