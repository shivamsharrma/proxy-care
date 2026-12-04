import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/models/app_language.dart';
import '../l10n/locale_preference.dart';
import 'app_language_controller.dart';
import 'auth_providers.dart';

/// Where the chosen language is kept on the device.
final localePreferenceProvider = Provider<LocalePreference>(
  (ref) => LocalePreference(ref.watch(secureKeyValueStoreProvider)),
);

/// The language the app is shown in; English until a choice is saved.
/// `main.dart` loads it before the first frame.
final appLanguageProvider = AsyncNotifierProvider<AppLanguageController, AppLanguage>(
  AppLanguageController.new,
);
