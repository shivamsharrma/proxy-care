/// Why an age is not accepted.
enum AgeProblem {
  /// Required but empty.
  missing,

  /// Not a whole number between the form's limits.
  outOfRange,
}

/// An age typed as digits: a whole number from [min] to [max]. Pure Dart.
final class AgeRule {
  /// Creates the rule; an empty age is allowed unless [isRequired].
  const AgeRule({required this.min, required this.max, required this.isRequired});

  /// The youngest accepted age.
  final int min;

  /// The oldest accepted age.
  final int max;

  /// Whether an age must be given.
  final bool isRequired;

  /// The most digits an age can have.
  static const maxDigits = 3;

  /// Why [text] is not an acceptable age, or null when it is.
  AgeProblem? problemOf(String text) {
    if (text.isEmpty) return isRequired ? AgeProblem.missing : null;
    final age = int.tryParse(text);
    if (age == null || age < min || age > max) return AgeProblem.outOfRange;
    return null;
  }

  /// [text] as an age, or null when it is empty.
  int? parse(String text) => int.tryParse(text);
}
