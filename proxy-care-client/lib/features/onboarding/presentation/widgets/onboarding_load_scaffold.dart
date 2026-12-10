import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/shared/widgets/load_failed.dart';
import 'package:proxy_care_client/features/onboarding/presentation/widgets/onboarding_scaffold.dart';

/// A form screen while its saved details load, or when they could not be
/// loaded (with Retry).
class OnboardingLoadScaffold extends StatelessWidget {
  const OnboardingLoadScaffold.loading({super.key, required this.title, this.onBack}) : loadFailed = null;

  OnboardingLoadScaffold.failed({
    super.key,
    required this.title,
    this.onBack,
    required String message,
    required String retryLabel,
    required VoidCallback onRetry,
  }) : loadFailed = LoadFailed(message: message, retryLabel: retryLabel, onRetry: onRetry);

  final String title;
  final VoidCallback? onBack;
  final LoadFailed? loadFailed;

  @override
  Widget build(BuildContext context) {
    return OnboardingScaffold(
      title: title,
      onBack: onBack,
      body: loadFailed ?? const Center(child: CircularProgressIndicator()),
    );
  }
}
