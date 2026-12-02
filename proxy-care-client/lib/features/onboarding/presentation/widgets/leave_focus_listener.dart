import 'package:material_ui/material_ui.dart';

/// Calls [onLeave] when focus leaves the field in [child], so a form can
/// show the field's error from then on.
class LeaveFocusListener extends StatelessWidget {
  /// Creates the listener.
  const LeaveFocusListener({super.key, required this.onLeave, required this.child});

  /// Called when focus leaves [child].
  final VoidCallback onLeave;

  /// The field.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (hasFocus) {
        if (!hasFocus) onLeave();
      },
      child: child,
    );
  }
}
