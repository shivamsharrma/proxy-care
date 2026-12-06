import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Hides the widget Flutter shows when `build` throws: empty space unless
/// [showDetails] (debug), so no exception text reaches the user. The error is
/// still reported through `FlutterError.onError`. Returns a callback that
/// restores the previous builder.
void Function() installErrorWidgetBuilder({bool showDetails = kDebugMode}) {
  final previousErrorWidgetBuilder = ErrorWidget.builder;
  if (!showDetails) {
    ErrorWidget.builder = (_) => const SizedBox.shrink();
  }
  return () => ErrorWidget.builder = previousErrorWidgetBuilder;
}
