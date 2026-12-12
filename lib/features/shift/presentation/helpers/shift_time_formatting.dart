import 'package:easy_localization/easy_localization.dart' show StringTranslateExtension;
import 'package:intl/intl.dart' show DateFormat;

import '../../../../core/localization/locale_keys.dart';

/// «6:00 م» / «6:00 PM»: 12-hour clock in the phone's time zone.
String clockOf(DateTime moment) {
  final local = moment.toLocal();
  final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minutes = local.minute.toString().padLeft(2, '0');
  final period =
      local.hour < 12 ? LocaleKeys.commonAm.tr() : LocaleKeys.commonPm.tr();
  return '$hour12:$minutes $period';
}

/// «الخميس 29 أكتوبر» / «Thursday 29 October». The day number is always
/// written with Western digits, like every number in the design.
String dayAndDateOf(DateTime moment, String languageCode) {
  final local = moment.toLocal();
  final weekday = DateFormat('EEEE', languageCode).format(local);
  final month = DateFormat('MMMM', languageCode).format(local);
  return '$weekday ${local.day} $month';
}
