/// The message an Add family member field shows, chosen by the form
/// controller; the widget only looks up its words.
enum FamilyMemberFieldError {
  fullNameMissing,
  fullNameTooShort,
  fullNameTooLong,
  fullNameInvalidCharacters,
  ageMissing,
  ageOutOfRange,
  relationMissing,
  sexMissing,
  mobileInvalid,
  addressMissing,
  mobilityMissing,
}
