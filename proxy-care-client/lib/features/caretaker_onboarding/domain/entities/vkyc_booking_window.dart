import 'package:proxy_care_client/core/formatting/date_time_rules.dart';

/// The times a caretaker may book the video KYC call for (C4, and
/// rescheduling on C6): today and the next [daysAhead] days, from 9:00 AM
/// to 6:00 PM in India time, every 30 minutes, at least an hour from now.
/// India time is a fixed +05:30, whatever the device's zone. Pure Dart.
///
/// The server accepts any future time; this window only shapes the picker.
final class VkycBookingWindow {
  /// Creates the window in [zone].
  const VkycBookingWindow({this.zone = ServiceTimeZone.india});

  /// The zone the window's hours are in.
  final ServiceTimeZone zone;

  /// How many days after today can be chosen.
  static const daysAhead = 7;

  /// The first time of a day, in minutes after midnight (9:00 AM).
  static const firstMinuteOfDay = 9 * 60;

  /// The last time of a day, in minutes after midnight (6:00 PM).
  static const lastMinuteOfDay = 18 * 60;

  /// The gap between two offered times.
  static const step = Duration(minutes: 30);

  /// How far ahead of [now] the earliest offered time is.
  static const minimumLead = Duration(hours: 1);

  /// The days with at least one time left, as civil dates (UTC midnight),
  /// from today in [zone].
  List<DateTime> daysFrom(DateTime now) {
    final today = _civilDate(zone.toWallClock(now));
    return [
      for (var offset = 0; offset <= daysAhead; offset++)
        if (timesOn(today.add(Duration(days: offset)), now).isNotEmpty) today.add(Duration(days: offset)),
    ];
  }

  /// The times offered on the civil [day], as instants, earliest first.
  List<DateTime> timesOn(DateTime day, DateTime now) {
    final earliest = now.add(minimumLead);
    return [
      for (var minute = firstMinuteOfDay; minute <= lastMinuteOfDay; minute += step.inMinutes)
        if (!zone.instantAt(day, minute ~/ 60, minute % 60).isBefore(earliest)) zone.instantAt(day, minute ~/ 60, minute % 60),
    ];
  }

  /// The civil date (UTC midnight) [instant] falls on in [zone].
  DateTime dayOf(DateTime instant) => _civilDate(zone.toWallClock(instant));

  /// Whether the call time [at] is no longer in the future at [now] (the
  /// server would reject it).
  static bool hasPassed(DateTime at, DateTime now) => !at.isAfter(now);

  static DateTime _civilDate(DateTime wallClock) => DateTime.utc(wallClock.year, wallClock.month, wallClock.day);
}
