import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'app_routes.dart';
import 'core/config/app_variant.dart';
import 'core/di/bootstrap.dart';
import 'core/di/config_providers.dart';
import 'core/di/error_providers.dart';
import 'core/di/locale_providers.dart';
import 'core/di/router_providers.dart';
import 'core/error/reporting/error_reporter.dart';
import 'core/error/reporting/global_error_handlers.dart';

void main() {
  ErrorReporter? reporter;
  runGuardedZone(
    () async {
      // A build without a valid APP_VARIANT throws EnvConfigException here.
      final variant = AppVariant.fromEnvironment();
      final container = await bootstrap(
        variant: variant,
        overrides: [
          routeModulesProvider.overrideWith(
            (ref) => routeModulesFor(
              ref.watch(appVariantProvider),
              ref.watch(envProvider),
            ),
          ),
          ...onboardingOverridesFor(variant),
        ],
      );
      reporter = container.read(errorReporterProvider);
      // The saved language is read before the first frame, so a Hindi
      // choice shows at once after a restart.
      await container.read(appLanguageProvider.future);
      runApp(
        UncontrolledProviderScope(
          container: container,
          child: const ProxyCareApp(),
        ),
      );
    },
    errorReporter: () => reporter,
  );
}
