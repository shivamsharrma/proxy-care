import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/models/app_language.dart';
import 'error_providers.dart';
import 'locale_providers.dart';

/// The app's language: the saved choice, English until one is saved. A
/// failed read or write is reported and the app keeps working in the
/// language on screen.
final class AppLanguageController extends AsyncNotifier<AppLanguage> {
  @override
  Future<AppLanguage> build() async {
    try {
      return await ref.watch(localePreferenceProvider).read() ?? AppLanguage.english;
    } on Exception catch (error, stackTrace) {
      ref.read(errorReporterProvider).report(error, stackTrace, context: 'locale');
      return AppLanguage.english;
    }
  }

  /// Shows the app in [language] at once and saves the choice.
  Future<void> select(AppLanguage language) async {
    state = AsyncData(language);
    try {
      await ref.read(localePreferenceProvider).write(language);
    } on Exception catch (error, stackTrace) {
      ref.read(errorReporterProvider).report(error, stackTrace, context: 'locale');
    }
  }
}
