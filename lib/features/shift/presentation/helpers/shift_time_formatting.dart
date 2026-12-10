import 'package:intl/intl.dart' show DateFormat;

/// «06:00»: 24-hour clock in the phone's time zone, as the design shows.
String clockOf(DateTime moment) {
  final local = moment.toLocal();
  final hours = local.hour.toString().padLeft(2, '0');
  final minutes = local.minute.toString().padLeft(2, '0');
  return '$hours:$minutes';
}

/// «الخميس 29 أكتوبر» / «Thursday 29 October». The day number is always
/// written with Western digits, like every number in the design.
String dayAndDateOf(DateTime moment, String languageCode) {
  final local = moment.toLocal();
  final weekday = DateFormat('EEEE', languageCode).format(local);
  final month = DateFormat('MMMM', languageCode).format(local);
  return '$weekday ${local.day} $month';
}
