/// Vendor-independent crash reporting; the MVP uses [NoopCrashReporter].
///
/// A [CrashReport] carries only the error's type, stack trace and where it
/// was caught, never the error or its message (they can hold patient data
/// or tokens).
library;

/// What is sent to a crash-reporting service.
final class CrashReport {
  const CrashReport({
    required this.errorType,
    required this.stackTrace,
    this.context,
    this.fatal = false,
  });

  /// Builds a report from an [error] without keeping the error itself.
  factory CrashReport.from(
    Object error,
    StackTrace stackTrace, {
    String? context,
    bool fatal = false,
  }) => CrashReport(
    errorType: error.runtimeType.toString(),
    stackTrace: stackTrace,
    context: context,
    fatal: fatal,
  );

  /// The error's runtime type, e.g. `StateError`.
  final String errorType;

  /// Where the error was thrown.
  final StackTrace stackTrace;

  /// Where it was caught (`flutter`, `platform`, `zone`, `repository`).
  final String? context;

  /// Whether nothing handled the error.
  final bool fatal;
}

/// Sends [CrashReport]s to a crash-reporting service.
abstract interface class CrashReporter {
  /// Must not throw.
  void record(CrashReport crashReport);
}

/// Discards every report (crash reporting is not set up in the MVP).
final class NoopCrashReporter implements CrashReporter {
  const NoopCrashReporter();

  @override
  void record(CrashReport crashReport) {}
}
