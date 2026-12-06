import 'package:proxy_care_client/core/formatting/india_display_formatters.dart';
import 'package:proxy_care_client/core/l10n/generated/app_localizations.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/domain/entities/vkyc_booking_window.dart';

/// The words the caretaker screens show for the video KYC call time.
extension CaretakerCallTimeLabels on AppLocalizations {
  /// A call time in India time, e.g. "Tomorrow, 11:00 AM"; days after
  /// the day after tomorrow show their date ("Fri, 4 Dec, 11:00 AM").
  String callTimeLabel(DateTime callAt, {required DateTime now, required IndiaDisplayFormatters formatters, VkycBookingWindow window = const VkycBookingWindow()}) =>
      caretakerCallAt(callDayLabel(window.dayOf(callAt), now: now, formatters: formatters, window: window), formatters.clockTimeInZone(callAt));

  /// "Today", "Tomorrow", "Day after tomorrow" or the date of the civil
  /// [day], relative to [now] in India time.
  String callDayLabel(DateTime day, {required DateTime now, required IndiaDisplayFormatters formatters, VkycBookingWindow window = const VkycBookingWindow()}) =>
      switch (day.difference(window.dayOf(now)).inDays) {
        0 => caretakerDayToday,
        1 => caretakerDayTomorrow,
        2 => caretakerDayAfterTomorrow,
        _ => formatters.shortCivilDate(day),
      };
}
