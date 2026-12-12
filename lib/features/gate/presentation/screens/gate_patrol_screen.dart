import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../domain/entities/gate_patrol_point_entity.dart';
import '../gate_routes.dart';
import '../widgets/gate_patrol/gate_patrol_actions_widget.dart';
import '../widgets/gate_patrol/gate_patrol_body.dart';
import '../widgets/gate_patrol/gate_patrol_progress_chip_widget.dart';

class GatePatrolScreen extends StatelessWidget {
  const GatePatrolScreen({super.key});

  GatePatrolPointEntity get _point => GatePatrolPointEntity(
        number: 5,
        name: LocaleKeys.gateSampleStairs5.tr(),
        checkFor: LocaleKeys.gateSampleStairsCheck.tr(),
        distanceMeters: 180,
        nextPointName: LocaleKeys.gateSampleZoneBWall.tr(),
        doneCount: 4,
        totalCount: 9,
      );

  @override
  Widget build(BuildContext context) {
    final point = _point;
    return AppScaffold(
      surface: AppSurface.light,
      backRow: AppBackRow(
        title: LocaleKeys.gatePatrolTitle.tr(),
        trailingAction: GatePatrolProgressChipWidget(
            doneCount: point.doneCount, totalCount: point.totalCount),
      ),
      body: GatePatrolBody(point: point),
      pinned: GatePatrolActionsWidget(
        onScanPressed: () => context.pushReplacement(GateRoutes.patrolRecorded),
        onCantFindPressed: () {},
      ),
    );
  }
}
