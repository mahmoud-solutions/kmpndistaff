import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_fact_data.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/admin_attendance_entity.dart';
import '../widgets/admin_attendance/admin_attendance_body.dart';

class AdminAttendanceScreen extends StatelessWidget {
  const AdminAttendanceScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.commonAll.tr(),
        LocaleKeys.adminAttendanceLate.tr(),
        LocaleKeys.adminAttendanceAbsent.tr(),
      ];

  String _arrived(String expected, String arrived) =>
      LocaleKeys.adminAttendanceExpectedArrived.tr(
        namedArgs: {
          'time': formatClock(expected),
          'arrived': formatClock(arrived)
        },
      );

  List<AdminAttendanceEntity> get _people => [
        AdminAttendanceEntity(
          id: 'ayman-farouk',
          letter: LocaleKeys.adminSampleAymanLetter.tr(),
          name: LocaleKeys.adminSampleAymanName.tr(),
          line: LocaleKeys.adminAttendanceExpectedNoClockIn
              .tr(namedArgs: {'time': formatClock('14:00')}),
          isLate: true,
        ),
        AdminAttendanceEntity(
          id: 'mahmoud-fathy',
          letter: LocaleKeys.adminSampleMahmoudLetter.tr(),
          name: LocaleKeys.adminSampleMahmoudName.tr(),
          line: _arrived('06:00', '05:54'),
          isLate: false,
        ),
        AdminAttendanceEntity(
          id: 'tamer-saleh',
          letter: LocaleKeys.adminSampleTamerLetter.tr(),
          name: LocaleKeys.adminSampleTamerName.tr(),
          line: _arrived('08:00', '07:58'),
          isLate: false,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.adminMoreAttendance.tr()),
      body: AdminAttendanceBody(
        filters: _filters,
        facts: [
          AppFactData(
              number: ltrIsolate('19'),
              words: LocaleKeys.adminAttendanceOnTime.tr()),
          AppFactData(
              number: ltrIsolate('1'),
              words: LocaleKeys.adminAttendanceLateWords.tr()),
          AppFactData(
              number: ltrIsolate('1'),
              words: LocaleKeys.adminAttendanceAbsentWords.tr()),
        ],
        people: _people,
      ),
    );
  }
}
