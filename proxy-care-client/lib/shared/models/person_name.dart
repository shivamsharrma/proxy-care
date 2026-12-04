/// Why a full name is not accepted.
enum PersonNameProblem {
  /// Empty or only spaces.
  missing,

  /// Shorter than the form's minimum.
  tooShort,

  /// Longer than the form's maximum.
  tooLong,

  /// Has a character other than an English or Hindi letter, a space or
  /// `.'-`.
  invalidCharacters,
}

/// The full-name rule shared by every form that asks for a person's name,
/// mirroring the backend's `PersonName`: English or Hindi letters, spaces
/// and `.'-`, with at least one letter. The name is trimmed first; each
/// form passes its own length limits. Pure Dart.
///
/// PII: never log a name.
abstract final class PersonName {
  // Devanagari marks combine, so each follows a Devanagari letter or mark.
  static final RegExp _pattern = RegExp(
    r'^(?=.*[A-Za-z\u0904-\u0939\u0958-\u0961\u0972-\u097F])'
    r"(?:[A-Za-z .'\-]|[\u0904-\u0939\u0958-\u0961\u0972-\u097F][\u0901-\u0903\u093C\u093E-\u094C\u094D\u0962-\u0963]*)*$",
  );

  /// [raw] without leading and trailing spaces, as it is saved.
  static String normalize(String raw) => raw.trim();

  /// Why [raw] is not an acceptable name of [minLength] to [maxLength]
  /// characters, or null when it is.
  static PersonNameProblem? problemOf(String raw, {required int minLength, required int maxLength}) {
    final name = normalize(raw);
    if (name.isEmpty) return PersonNameProblem.missing;
    if (name.length < minLength) return PersonNameProblem.tooShort;
    if (name.length > maxLength) return PersonNameProblem.tooLong;
    if (!_pattern.hasMatch(name)) return PersonNameProblem.invalidCharacters;
    return null;
  }

  /// Up to two initials of [name] (first and last word), upper-cased:
  /// "Suresh Sharma" → "SS".
  static String initialsOf(String name) {
    final words = normalize(name).split(RegExp(r'\s+')).where((word) => word.isNotEmpty).toList();
    if (words.isEmpty) return '';
    if (words.length == 1) return _firstLetterOf(words.first).toUpperCase();
    return '${_firstLetterOf(words.first)}${_firstLetterOf(words.last)}'.toUpperCase();
  }

  static String _firstLetterOf(String word) => String.fromCharCode(word.runes.first);
}
