import 'dart:async';

import 'package:flutter/foundation.dart';

import 'error_reporter.dart';

/// Sends framework errors ([FlutterError.onError]) and platform errors
/// ([PlatformDispatcher.onError]) to [errorReporter]. The previous framework
/// handler still runs. Web never calls the platform handler: also use
/// [runGuardedZone]. Returns a callback that restores the previous handlers.
VoidCallback installGlobalErrorHandlers(ErrorReporter errorReporter) {
  final previousFlutterHandler = FlutterError.onError;
  final previousPlatformHandler = PlatformDispatcher.instance.onError;

  FlutterError.onError = (details) {
    errorReporter.report(
      details.exception,
      details.stack ?? StackTrace.empty,
      context: 'flutter',
    );
    previousFlutterHandler?.call(details);
  };

  PlatformDispatcher.instance.onError = (error, stackTrace) {
    errorReporter.report(error, stackTrace, context: 'platform');
    return true;
  };

  return () {
    FlutterError.onError = previousFlutterHandler;
    PlatformDispatcher.instance.onError = previousPlatformHandler;
  };
}

/// Runs [body] (the whole app start-up) in a guarded zone, so uncaught
/// asynchronous errors are reported on every platform, including web.
///
/// [errorReporter] is looked up when an error arrives, since it exists only
/// once [body] has built the container. Earlier errors go to the root zone,
/// so a broken start-up fails loudly.
void runGuardedZone(
  void Function() body, {
  required ErrorReporter? Function() errorReporter,
}) {
  runZonedGuarded(body, (error, stackTrace) {
    final current = errorReporter();
    if (current == null) {
      Zone.root.handleUncaughtError(error, stackTrace);
      return;
    }
    current.report(error, stackTrace, context: 'zone');
  });
}
