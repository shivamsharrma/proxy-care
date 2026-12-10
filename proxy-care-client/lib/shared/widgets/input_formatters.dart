import 'package:flutter/services.dart';

/// Input restrictions for text fields, so a field only ever holds what it
/// accepts (typed or pasted).
abstract final class PcInputFormatters {
  /// Digits only, at most [maxLength] of them. Other characters are
  /// dropped, so "98765-43210" becomes "9876543210".
  static List<TextInputFormatter> digits({required int maxLength}) => [
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(maxLength),
  ];

  /// Upper-cases letters as they are typed (for example an IFSC code).
  static final TextInputFormatter upperCase = TextInputFormatter.withFunction(
    (oldValue, newValue) => newValue.copyWith(text: newValue.text.toUpperCase()),
  );
}
