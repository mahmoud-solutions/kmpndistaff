import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/gate_visit_entity.dart';
import '../widgets/gate_inside/gate_inside_body.dart';

class GateInsideScreen extends StatelessWidget {
  const GateInsideScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.gateInsideFilterAll.tr(namedArgs: {'count': '42'}),
        LocaleKeys.gateInsideFilterVisitors.tr(namedArgs: {'count': '12'}),
        LocaleKeys.gateInsideFilterWorkers.tr(namedArgs: {'count': '8'}),
        LocaleKeys.gateInsideFilterCars.tr(namedArgs: {'count': '15'}),
        LocaleKeys.gateInsideFilterDeliveries.tr(namedArgs: {'count': '7'}),
      ];

  List<GateVisitEntity> get _visits => [
        GateVisitEntity(
          letter: LocaleKeys.gateSampleDinaLetter.tr(),
          title: LocaleKeys.gateSampleDinaName.tr(),
          subtitle: LocaleKeys.gateSampleDinaInsideLine.tr(),
          time: LocaleKeys.gateSampleHours6.tr(),
          isLate: true,
        ),
        GateVisitEntity(
          letter: LocaleKeys.gateSampleAhmedLetter.tr(),
          title: LocaleKeys.gateSampleAhmedName.tr(),
          subtitle: LocaleKeys.gateSampleAhmedLine.tr(),
          time: LocaleKeys.gateSampleHour1.tr(),
        ),
        GateVisitEntity(
          letter: LocaleKeys.gateSampleRaniaLetter.tr(),
          title: LocaleKeys.gateSampleRaniaName.tr(),
          subtitle: LocaleKeys.gateSampleRaniaInsideLine.tr(),
          time: LocaleKeys.gateSampleHours3.tr(),
        ),
        GateVisitEntity(
          icon: AppIcons.car,
          title: LocaleKeys.gateSampleTucsonName.tr(),
          subtitle: LocaleKeys.gateSampleTucsonLine.tr(),
          time: LocaleKeys.gateSampleHours5.tr(),
        ),
        GateVisitEntity(
          icon: AppIcons.package,
          title: LocaleKeys.gateSampleCourierName.tr(),
          subtitle: LocaleKeys.gateSampleCourierLine.tr(),
          time: LocaleKeys.gateSampleMinutes20.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: GateInsideBody(
          totalCount: 42,
          overstayedCount: 3,
          filters: _filters,
          visits: _visits),
    );
  }
}
