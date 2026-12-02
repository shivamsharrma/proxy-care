import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'date_time_rules.dart';

/// Every user-facing date, time, number and amount format, in one place.
/// Features never build `DateFormat` or `NumberFormat` themselves.
///
/// - Instants are shown in [zone] (see `date_time_rules.dart`).
/// - Numbers and amounts use Indian digit grouping (`1,23,456`).
/// - Amounts are integer paise, as in the API; never `double` rupees.
///
/// Call [initialize] once before use (bootstrap does).
final class IndiaDisplayFormatters {
  /// Creates formatters for the [language] (an ARB locale such as `en`)
  /// in India.
  IndiaDisplayFormatters({
    String language = 'en',
    this.zone = ServiceTimeZone.india,
  }) : _date = DateFormat('d MMM y', language),
       _time = DateFormat('h:mm a', language),
       _shortDay = DateFormat('EEE, d MMM', language),
       _weekday = DateFormat('EEE', language),
       _number = NumberFormat.decimalPattern('${language}_IN'),
       _language = language;

  /// Loads the date symbols of every locale. Must complete before the first
  /// formatter is created.
  static Future<void> initialize() => initializeDateFormatting();

  /// The zone instants are shown in.
  final ServiceTimeZone zone;

  final DateFormat _date;
  final DateFormat _time;
  final DateFormat _shortDay;
  final DateFormat _weekday;
  final NumberFormat _number;
  final String _language;

  /// A civil date: `15 Nov 2026`.
  String civilDate(DateTime date) => _date.format(date);

  /// The date of an [instant] in [zone]: `15 Nov 2026`.
  String dateInZone(DateTime instant) => _date.format(zone.toWallClock(instant));

  /// The time of an [instant] in [zone]: `10:30 AM IST`.
  String timeInZone(DateTime instant) => '${_time.format(zone.toWallClock(instant))} ${zone.name}';

  /// The clock time of an [instant] in [zone], without the zone name:
  /// `10:30 AM`. Only where the screen already says the zone.
  String clockTimeInZone(DateTime instant) => _time.format(zone.toWallClock(instant));

  /// A civil date with its weekday: `Fri, 4 Dec`.
  String shortCivilDate(DateTime date) => _shortDay.format(date);

  /// The short weekday of a civil date: `Fri`.
  String weekdayOf(DateTime date) => _weekday.format(date);

  /// Date and time of an [instant] in [zone]: `15 Nov 2026, 10:30 AM IST`.
  String dateTimeInZone(DateTime instant) => '${dateInZone(instant)}, ${timeInZone(instant)}';

  /// A number with grouping: `1,23,456.5`.
  String number(num value) => _number.format(value);

  /// An amount in [paise] as rupees: `₹1,099`, or `₹1,099.50`.
  String rupeesFromPaise(int paise) => NumberFormat.currency(
    locale: '${_language}_IN',
    symbol: '₹',
    decimalDigits: paise % 100 == 0 ? 0 : 2,
  ).format(paise / 100);
}
