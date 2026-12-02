import '../../shared/models/app_language.dart';
import '../security/secure_key_value_store.dart';

/// The language the user picked, kept on the device so it survives a
/// restart. Not tied to a session: signing out keeps it.
final class LocalePreference {
  /// Creates the preference over [store].
  const LocalePreference(this.store);

  /// Where the choice is kept.
  final SecureKeyValueStore store;

  /// The storage key.
  static const storageKey = 'proxycare.app_language';

  /// The saved language, or null when none was saved. Throws
  /// [SecureStorageException].
  Future<AppLanguage?> read() async => AppLanguage.fromLanguageCode(await store.read(storageKey));

  /// Saves [language]. Throws [SecureStorageException].
  Future<void> write(AppLanguage language) => store.write(storageKey, language.languageCode);
}
