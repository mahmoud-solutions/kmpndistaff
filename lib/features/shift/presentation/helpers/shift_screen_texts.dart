import 'package:easy_localization/easy_localization.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../domain/entities/break_kind.dart';
import '../../domain/entities/shift_period.dart';

/// «الصباحية» / «Morning»… for a period the server sent.
String shiftPeriodName(ShiftPeriod? period) => switch (period) {
      ShiftPeriod.morning => LocaleKeys.adminShiftsMorning.tr(),
      ShiftPeriod.evening => LocaleKeys.adminShiftsEvening.tr(),
      ShiftPeriod.night => LocaleKeys.adminShiftsNight.tr(),
      null => LocaleKeys.shiftPreviousShift.tr(),
    };

String breakKindTitle(BreakKind kind) => switch (kind) {
      BreakKind.prayer => LocaleKeys.breakTimePrayer.tr(),
      BreakKind.food => LocaleKeys.breakTimeFood.tr(),
      BreakKind.rest || BreakKind.techPause => LocaleKeys.breakTimeRest.tr(),
    };

String breakKindStartLabel(BreakKind kind) => switch (kind) {
      BreakKind.prayer => LocaleKeys.breakTimeStartPrayer.tr(),
      BreakKind.food => LocaleKeys.breakTimeStartFood.tr(),
      BreakKind.rest ||
      BreakKind.techPause =>
        LocaleKeys.breakTimeStartRest.tr(),
    };
