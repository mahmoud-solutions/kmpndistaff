import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_info_list.dart';
import '../../../domain/entities/gate_patrol_point_entity.dart';
import 'gate_patrol_point_heading_widget.dart';
import 'gate_patrol_target_widget.dart';

class GatePatrolBody extends StatelessWidget {
  const GatePatrolBody({super.key, required this.point});

  final GatePatrolPointEntity point;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: GatePatrolTargetWidget()),
          Gap.h24,
          GatePatrolPointHeadingWidget(number: point.number, name: point.name),
          Gap.h24,
          AppCard(
            child: AppInfoList(
              lines: [
                AppInfoLineData(
                  icon: AppIcons.searchCheck,
                  label: LocaleKeys.gatePatrolCheckFor.tr(),
                  value: point.checkFor,
                ),
                if (point.distanceMeters case final meters?)
                  AppInfoLineData(
                    icon: AppIcons.footprints,
                    label: LocaleKeys.gatePatrolDistance.tr(),
                    value: LocaleKeys.gatePatrolMeters
                        .tr(namedArgs: {'count': ltrIsolate('$meters')}),
                  ),
                if (point.nextPointName case final next?)
                  AppInfoLineData(
                    icon: forwardArrowIcon(context),
                    label: LocaleKeys.gatePatrolNextPoint.tr(),
                    value: next,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
