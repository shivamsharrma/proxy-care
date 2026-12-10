import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:proxy_care_client/shared/widgets/load_failed.dart';

/// The part of a screen that depends on loaded data: [data] once there is
/// a value (kept if a refresh fails), [loading] while there is none, and a
/// "couldn't load" note with Retry when loading failed.
class AsyncValueBody<T> extends StatelessWidget {
  const AsyncValueBody({
    super.key,
    required this.asyncValue,
    required this.data,
    required this.loading,
    required this.failedMessage,
    required this.retryLabel,
    required this.onRetry,
  });

  final AsyncValue<T> asyncValue;
  final Widget Function(T value) data;
  final Widget loading;
  final String failedMessage;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return asyncValue.when(
      skipError: true,
      data: data,
      loading: () => loading,
      error: (_, _) => LoadFailed(message: failedMessage, retryLabel: retryLabel, onRetry: onRetry),
    );
  }
}
