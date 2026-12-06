import '../../logging/app_logger.dart';
import 'crash_reporter.dart';
import 'error_reporter.dart';

/// Writes errors to the [AppLogger] and forwards a privacy-safe
/// [CrashReport] to the [CrashReporter].
final class LoggerErrorReporter implements ErrorReporter {
  const LoggerErrorReporter(this._appLogger, {required this._crashReporter});

  final AppLogger _appLogger;

  final CrashReporter _crashReporter;

  static const Set<String> _uncaughtContexts = {'flutter', 'platform', 'zone'};

  @override
  void report(Object error, StackTrace stackTrace, {String? context}) {
    _appLogger.error(
      'Unhandled error',
      fields: {'context': ?context},
      error: error,
      stackTrace: stackTrace,
    );
    _crashReporter.record(
      CrashReport.from(
        error,
        stackTrace,
        context: context,
        fatal: _uncaughtContexts.contains(context),
      ),
    );
  }
}
