import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/planner_technician_entity.dart';
import '../widgets/planner_technicians/planner_technicians_body.dart';

class PlannerTechniciansScreen extends StatelessWidget {
  const PlannerTechniciansScreen({super.key});

  List<PlannerTechnicianEntity> get _technicians {
    final available = LocaleKeys.plannerTechniciansAvailable.tr();
    return [
      PlannerTechnicianEntity(
        letter: LocaleKeys.plannerSampleTamerLetter.tr(),
        name: LocaleKeys.plannerSampleTamerName.tr(),
        line: LocaleKeys.plannerSampleTamerLine.tr(),
        statusIcon: AppIcons.circleCheck,
        statusLabel: available,
      ),
      PlannerTechnicianEntity(
        letter: LocaleKeys.plannerSampleAhmedLetter.tr(),
        name: LocaleKeys.plannerSampleAhmedName.tr(),
        line: LocaleKeys.plannerSampleAhmedLine.tr(),
        statusIcon: AppIcons.coffee,
        statusLabel: LocaleKeys.plannerTechniciansOnBreak.tr(),
      ),
      PlannerTechnicianEntity(
        letter: LocaleKeys.plannerSampleHassanLetter.tr(),
        name: LocaleKeys.plannerSampleHassanName.tr(),
        line: LocaleKeys.plannerSampleHassanLine.tr(),
        statusIcon: AppIcons.circleCheck,
        statusLabel: available,
      ),
      PlannerTechnicianEntity(
        letter: LocaleKeys.plannerSampleMohamedLetter.tr(),
        name: LocaleKeys.plannerSampleMohamedName.tr(),
        line: LocaleKeys.plannerSampleMohamedLine.tr(),
        statusIcon: AppIcons.circleCheck,
        statusLabel: available,
      ),
      PlannerTechnicianEntity(
        letter: LocaleKeys.plannerSampleKarimLetter.tr(),
        name: LocaleKeys.plannerSampleKarimName.tr(),
        line: LocaleKeys.plannerSampleKarimLine.tr(),
        statusIcon: AppIcons.truck,
        statusLabel: LocaleKeys.plannerTechniciansOutside.tr(),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: PlannerTechniciansBody(
        filters: [
          LocaleKeys.commonAll.tr(),
          LocaleKeys.plannerNewTaskPlumbing.tr(),
          LocaleKeys.plannerNewTaskElectricity.tr(),
          LocaleKeys.plannerNewTaskAc.tr(),
        ],
        technicians: _technicians,
      ),
    );
  }
}
