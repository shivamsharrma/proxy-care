/// Opens a public web page (Terms of Service, Privacy Policy) outside the
/// app's screens. Only URLs from the build configuration (`Env`) are
/// passed in, never URLs from links or user input.
abstract interface class ExternalLinkLauncher {
  /// Opens [url]; true when it was opened.
  Future<bool> open(Uri url);
}

/// Opens nothing until a launcher package is approved.
///
/// TODO(OQ-7): replace with a `url_launcher` implementation (in-app browser
/// view, so back returns to the app) once the package is approved
/// (security.md, Dependencies).
final class PendingExternalLinkLauncher implements ExternalLinkLauncher {
  /// Creates the launcher.
  const PendingExternalLinkLauncher();

  @override
  Future<bool> open(Uri url) async => false;
}
