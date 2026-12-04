/// A valid Indian mobile number: 10 digits starting with 6, 7, 8 or 9 (and
/// so never all zeros). Pure Dart.
///
/// PII: never log it, put it in a route or send it to analytics.
final class IndianMobileNumber {
  const IndianMobileNumber._(this.digits);

  /// The number for [digits], or null when they are not a valid mobile
  /// number.
  static IndianMobileNumber? tryParse(String digits) => _pattern.hasMatch(digits) ? IndianMobileNumber._(digits) : null;

  /// The number for an international [value] such as `+919876543210` (or
  /// `919876543210`, as the identity provider keeps it), or null when it is
  /// not an Indian mobile number.
  static IndianMobileNumber? tryParseInternational(String value) {
    final digits = value.startsWith('+') ? value.substring(1) : value;
    final callingCode = countryCode.substring(1);
    if (!digits.startsWith(callingCode)) return null;
    return tryParse(digits.substring(callingCode.length));
  }

  /// The number of digits in a mobile number.
  static const length = 10;

  /// The country calling code, as shown.
  static const countryCode = '+91';

  static final RegExp _pattern = RegExp(r'^[6-9][0-9]{9}$');

  /// The 10 national digits, for example `9876543210`.
  final String digits;

  /// E.164, for example `+919876543210`.
  String get e164 => '$countryCode$digits';

  /// As shown to the user, for example `+91 9876543210`.
  String get display => '$countryCode $digits';

  /// Only the first and last two digits visible, for example
  /// `+91 98XXXXXX10`.
  String get masked => '$countryCode ${digits.substring(0, 2)}${'X' * (length - 4)}${digits.substring(length - 2)}';

  @override
  bool operator ==(Object other) => other is IndianMobileNumber && other.digits == digits;

  @override
  int get hashCode => digits.hashCode;

  /// Omits the number (PII).
  @override
  String toString() => 'IndianMobileNumber(…)';
}
