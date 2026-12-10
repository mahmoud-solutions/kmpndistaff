import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/roles/staff_role.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/shift_handover_entity.dart';
import '../widgets/shift_start/shift_start_actions_widget.dart';
import '../widgets/shift_start/shift_start_body.dart';

class ShiftStartScreen extends StatelessWidget {
  const ShiftStartScreen({super.key, required this.role});

  final StaffRole role;

  ShiftHandoverEntity get _handover => ShiftHandoverEntity(
        fromLetter: LocaleKeys.shiftSampleFromLetter.tr(),
        fromName: LocaleKeys.shiftSampleFromName.tr(),
        shiftName: LocaleKeys.shiftSampleNightShift.tr(),
        handedOverAt: '05:52',
        note: LocaleKeys.shiftSampleNote.tr(),
      );

  @override
  Widget build(BuildContext context) {
    final handover = _handover;
    return AppScaffold(
      body: ShiftStartBody(
        greeting: LocaleKeys.commonGoodMorning
            .tr(namedArgs: {'name': role.staffNameKey.tr().split(' ').first}),
        date: LocaleKeys.shiftSampleDate.tr(),
        startTime: '06:00',
        endTime: '14:00',
        postName: role.postKey.tr(),
        roleName: role.titleKey.tr(),
        handover: handover,
      ),
      pinned: ShiftStartActionsWidget(
        fromName: handover.fromName,
        onStartPressed: () => context.go(role.homeLocation),
      ),
    );
  }
}
