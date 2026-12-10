/// A language the app is shown in. Pure Dart.
enum AppLanguage {
  /// English, the default.
  english('en'),

  /// Hindi.
  hindi('hi');

  const AppLanguage(this.languageCode);

  /// The ISO 639-1 code, as used by the app's locales.
  final String languageCode;

  /// The language for [languageCode], or null when the app has none.
  static AppLanguage? fromLanguageCode(String? languageCode) {
    for (final language in values) {
      if (language.languageCode == languageCode) return language;
    }
    return null;
  }
}
