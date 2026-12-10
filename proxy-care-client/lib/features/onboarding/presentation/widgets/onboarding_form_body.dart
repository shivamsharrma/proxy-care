import 'package:material_ui/material_ui.dart';

import 'package:proxy_care_client/core/theme/tokens/pc_spacing.dart';
import 'package:proxy_care_client/shared/widgets/failure_banner.dart';
import 'package:proxy_care_client/shared/widgets/screen_heading.dart';

/// The body of a form screen: the heading, then the [fields] (and any
/// banner after them) one under another, 16px apart.
class OnboardingFormBody extends StatelessWidget {
  const OnboardingFormBody({super.key, required this.heading, this.description, required this.fields, this.failureMessage});

  final String heading;
  final String? description;
  final List<Widget> fields;

  /// Why the last save failed, shown under the fields; null shows nothing.
  final String? failureMessage;

  @override
  Widget build(BuildContext context) {
    final failureMessage = this.failureMessage;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeading(heading: heading, description: description),
        const SizedBox(height: PcSpacing.space6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: PcSpacing.space4,
          children: [
            ...fields,
            if (failureMessage != null) FailureBanner(message: failureMessage),
          ],
        ),
      ],
    );
  }
}
