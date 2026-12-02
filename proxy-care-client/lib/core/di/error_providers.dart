import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../error/reporting/crash_reporter.dart';
import '../error/reporting/error_reporter.dart';
import '../error/reporting/logger_error_reporter.dart';
import 'observability_providers.dart';

/// Destination for errors that nothing else handled.
///
/// Override it to send errors to a crash-reporting service.
final errorReporterProvider = Provider<ErrorReporter>(
  (ref) => LoggerErrorReporter(
    ref.watch(loggerProvider),
    crashReporter: ref.watch(crashReporterProvider),
  ),
);

/// Crash-reporting service. A no-op until Firebase Crashlytics is added
/// (backlog LL-05); override it then. Receives only privacy-safe
/// `CrashReport`s.
final crashReporterProvider = Provider<CrashReporter>(
  (ref) => const NoopCrashReporter(),
);
