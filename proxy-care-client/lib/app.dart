import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/di/config_providers.dart';
import 'core/di/locale_providers.dart';
import 'core/di/router_providers.dart';
import 'core/l10n/generated/app_localizations.dart';
import 'core/theme/theme_providers.dart';
import 'shared/models/app_language.dart';

/// Root widget of the Proxy Care client.
///
/// Reads its configuration from Riverpod, so it must sit under a
/// `ProviderScope` (or `UncontrolledProviderScope`) that overrides
/// `envProvider`. Applies the Proxy Care theme and hands navigation to the
/// app's single router (`routerProvider`), in the language the user chose
/// (`appLanguageProvider`, English until one is chosen).
class ProxyCareApp extends ConsumerWidget {
  /// Creates the root widget.
  const ProxyCareApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appName = ref.watch(envProvider.select((env) => env.appName));
    final language = ref.watch(appLanguageProvider).value ?? AppLanguage.english;
    return MaterialApp.router(
      routerConfig: ref.watch(routerProvider),
      title: appName,
      theme: ref.watch(appThemeProvider),
      themeMode: ref.watch(appThemeModeProvider),
      locale: Locale(language.languageCode),
      // material_ui's own Material and Cupertino localizations: the
      // generated list names the framework's, which material_ui widgets do
      // not read, so Hindi would have none.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
