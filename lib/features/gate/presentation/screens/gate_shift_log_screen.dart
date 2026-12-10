import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/gate_visit_entity.dart';
import '../widgets/gate_shift_log/gate_shift_log_body.dart';

class GateShiftLogScreen extends StatelessWidget {
  const GateShiftLogScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.commonAll.tr(),
        LocaleKeys.gateLogFilterEntries.tr(),
        LocaleKeys.gateLogFilterRefusals.tr(),
        LocaleKeys.gateLogFilterManual.tr(),
      ];

  List<GateVisitEntity> get _entries => [
        GateVisitEntity(
          icon: AppIcons.logIn,
          title: LocaleKeys.gateSampleMostafaName.tr(),
          subtitle: LocaleKeys.gateSampleMostafaLine.tr(),
          time: '16:06',
        ),
        GateVisitEntity(
          icon: AppIcons.logIn,
          title: LocaleKeys.gateSampleAhmedName.tr(),
          subtitle: LocaleKeys.gateSampleAhmedLogLine.tr(),
          time: '16:02',
        ),
        GateVisitEntity(
          icon: AppIcons.ban,
          title: LocaleKeys.gateSampleTarekName.tr(),
          subtitle: LocaleKeys.gateSampleTarekLine.tr(),
          time: '15:48',
        ),
        GateVisitEntity(
          icon: AppIcons.ban,
          title: LocaleKeys.gateSampleDinaName.tr(),
          subtitle: LocaleKeys.gateSampleDinaLogLine.tr(),
          time: '12:30',
        ),
        GateVisitEntity(
          icon: AppIcons.logIn,
          title: LocaleKeys.gateSampleRaniaName.tr(),
          subtitle: LocaleKeys.gateSampleRaniaLogLine.tr(),
          time: '09:04',
        ),
        GateVisitEntity(
          icon: AppIcons.car,
          title: LocaleKeys.gateSampleOmarName.tr(),
          subtitle: LocaleKeys.gateSampleOmarLine.tr(),
          time: '08:40',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: GateShiftLogBody(
        entriesCount: 128,
        refusalsCount: 2,
        shiftStartTime: '06:00',
        filters: _filters,
        entries: _entries,
      ),
    );
  }
}
