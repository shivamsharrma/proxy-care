/// Receives errors that no other code handled.
abstract interface class ErrorReporter {
  /// [context] says where the error was caught, e.g. `flutter` or `platform`.
  void report(Object error, StackTrace stackTrace, {String? context});
}
